import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../core/logging/app_logger.dart';
import '../models/capsule.dart';
import '../models/geo_position.dart';
import '../repositories/repositories.dart';
import '../services/image_processor.dart';
import 'firestore_mappers.dart';

class FirebaseCapsuleRepository implements CapsuleRepository {
  FirebaseCapsuleRepository({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    ImageProcessor processor = const ImageProcessor(),
  }) : _db = firestore ?? FirebaseFirestore.instance,
       _storageOverride = storage,
       _processor = processor;

  final FirebaseFirestore _db;
  final FirebaseStorage? _storageOverride;

  // Resolved lazily so query-only use (and tests) need no Storage instance.
  FirebaseStorage get _storage => _storageOverride ?? FirebaseStorage.instance;
  final ImageProcessor _processor;

  static const _whereInLimit = 30;
  static const _batchSize = 450;

  CollectionReference<Map<String, dynamic>> get _capsules =>
      _db.collection(FirestorePaths.capsules);

  Reference _imageRef(String ownerId, String capsuleId) =>
      _storage.ref('userdata/$ownerId/capsules/$capsuleId/image.jpg');

  /// Frame [index] of a loop capsule (storage.rules allow frame_0..9).
  Reference _thumbRef(String ownerId, String capsuleId) =>
      _storage.ref('userdata/$ownerId/capsules/$capsuleId/thumb.jpg');

  Reference _frameRef(String ownerId, String capsuleId, int index) =>
      _storage.ref('userdata/$ownerId/capsules/$capsuleId/frame_$index.jpg');

  /// At most this many frames are kept (storage.rules, firestore.rules).
  static const maxFrames = 10;

  /// Longest side of the thumbnail (lists, chats, the map card).
  static const thumbSize = 400;

  List<Capsule> _map(QuerySnapshot<Map<String, dynamic>> snap) =>
      snap.docs.map((d) => FirestoreMappers.capsule(d.id, d.data())).toList();

  @override
  Stream<List<Capsule>> watchOwn(String uid) => _capsules
      .where('ownerId', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map(_map);

  @override
  Stream<List<Capsule>> watchCoAuthored(String uid) => _capsules
      .where('coAuthors', arrayContains: uid)
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map(_map);

  @override
  Future<void> leaveCoAuthors(String capsuleId, String uid) =>
      _capsules.doc(capsuleId).update({
        'coAuthors': FieldValue.arrayRemove([uid]),
      });

  @override
  Future<CoAuthorAsk> coAuthorAsk(String capsuleId, String uid) async {
    try {
      final data = (await _capsules.doc(capsuleId).get()).data();
      if (data == null) return CoAuthorAsk.none;
      bool has(String field) => switch (data[field]) {
        final List<dynamic> list => list.contains(uid),
        _ => false,
      };
      if (has('coAuthors')) return CoAuthorAsk.coAuthor;
      return has('coAuthorInvites') ? CoAuthorAsk.asked : CoAuthorAsk.none;
    } on FirebaseException {
      // Not theirs to see: no longer asked.
      return CoAuthorAsk.none;
    }
  }

  @override
  Future<void> answerCoAuthorAsk(
    String capsuleId,
    String uid, {
    required bool accept,
  }) => _capsules.doc(capsuleId).update({
    'coAuthorInvites': FieldValue.arrayRemove([uid]),
    if (accept) 'coAuthors': FieldValue.arrayUnion([uid]),
  });

  @override
  Future<Capsule?> getById(String id) async {
    try {
      final doc = await _capsules.doc(id).get();
      final data = doc.data();
      return data == null ? null : FirestoreMappers.capsule(doc.id, data);
    } on FirebaseException catch (e) {
      // Not visible to this user (private or no longer a friend).
      if (e.code == 'permission-denied') return null;
      rethrow;
    }
  }

  @override
  Future<List<Capsule>> sharedBy(String ownerId, {int limit = 30}) async {
    // Two equality queries (no composite index; each passes the rules on its
    // own), merged and sorted here.
    final snaps = await Future.wait([
      for (final privacy in [CapsulePrivacy.public, CapsulePrivacy.friends])
        _capsules
            .where('ownerId', isEqualTo: ownerId)
            .where('privacy', isEqualTo: privacy.name)
            .limit(limit)
            .get(),
    ]);
    final all = [for (final s in snaps) ..._map(s)]
      ..sort(
        (a, b) =>
            (b.takenAt ?? DateTime(0)).compareTo(a.takenAt ?? DateTime(0)),
      );
    return all;
  }

  @override
  Stream<Capsule?> watchById(String id) => _capsules
      .doc(id)
      .snapshots()
      .map((doc) {
        final data = doc.data();
        return data == null ? null : FirestoreMappers.capsule(doc.id, data);
      })
      .handleError((Object e) {
        // No longer visible (unfriended, privacy changed): the stream ends.
        if (e is! FirebaseException || e.code != 'permission-denied') throw e;
      });

  @override
  Stream<List<Capsule>> watchFriends(List<String> friendIds) {
    final ids = friendIds.toSet().toList();
    if (ids.isEmpty) return Stream.value(const []);
    final chunks = <List<String>>[
      for (var i = 0; i < ids.length; i += _whereInLimit)
        ids.sublist(
          i,
          i + _whereInLimit > ids.length ? ids.length : i + _whereInLimit,
        ),
    ];
    final streams = chunks
        .map(
          (chunk) => _capsules
              .where('ownerId', whereIn: chunk)
              .where('privacy', isEqualTo: CapsulePrivacy.friends.name)
              .snapshots()
              .map(_map),
        )
        .toList();
    return _combineLatest(streams);
  }

  @override
  Stream<List<Capsule>> watchPublicInBand(
    double minLat,
    double maxLat, {
    int limit = 300,
  }) => _capsules
      .where('privacy', isEqualTo: CapsulePrivacy.public.name)
      // GeoPoints sort by latitude first, so this is a latitude band.
      .where('location', isGreaterThanOrEqualTo: GeoPoint(minLat, -180))
      .where('location', isLessThanOrEqualTo: GeoPoint(maxLat, 180))
      .limit(limit)
      .snapshots()
      .map(_map);

  List<List<String>> _chunks(List<String> ids) => [
    for (var i = 0; i < ids.length; i += _whereInLimit)
      ids.sublist(
        i,
        i + _whereInLimit > ids.length ? ids.length : i + _whereInLimit,
      ),
  ];

  @override
  Stream<List<Capsule>> watchFriendsSince(
    List<String> friendIds,
    DateTime after, {
    int limit = 500,
  }) {
    final ids = friendIds.toSet().toList();
    if (ids.isEmpty) return Stream.value(const []);
    return _combineLatest([
      for (final chunk in _chunks(ids))
        _capsules
            .where('ownerId', whereIn: chunk)
            .where('privacy', isEqualTo: CapsulePrivacy.friends.name)
            .where('createdAt', isGreaterThan: Timestamp.fromDate(after))
            .orderBy('createdAt', descending: true)
            .limit(limit)
            .snapshots()
            .map(_map),
    ]);
  }

  @override
  Stream<List<Capsule>> watchPublicSince(DateTime after, {int limit = 500}) =>
      _capsules
          .where('privacy', isEqualTo: CapsulePrivacy.public.name)
          .where('createdAt', isGreaterThan: Timestamp.fromDate(after))
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .snapshots()
          .map(_map);

  @override
  Stream<List<CapsuleDeletion>> watchDeletionsSince(
    List<String> friendIds,
    DateTime after, {
    int limit = 500,
  }) {
    final deletions = _db.collection(FirestorePaths.capsuleDeletions);
    final since = Timestamp.fromDate(after);
    List<CapsuleDeletion> map(QuerySnapshot<Map<String, dynamic>> snap) => [
      for (final d in snap.docs)
        CapsuleDeletion(
          d.id,
          (d.data()['deletedAt'] as Timestamp?)?.toDate() ?? after,
        ),
    ];
    final ids = friendIds.toSet().toList();
    return _combineLatest([
      deletions
          .where('privacy', isEqualTo: CapsulePrivacy.public.name)
          .where('deletedAt', isGreaterThan: since)
          .orderBy('deletedAt', descending: true)
          .limit(limit)
          .snapshots()
          .map(map),
      for (final chunk in _chunks(ids))
        deletions
            .where('ownerId', whereIn: chunk)
            .where('privacy', isEqualTo: CapsulePrivacy.friends.name)
            .where('deletedAt', isGreaterThan: since)
            .orderBy('deletedAt', descending: true)
            .limit(limit)
            .snapshots()
            .map(map),
    ]);
  }

  @override
  Future<Capsule?> getCachedById(String id) async {
    try {
      final doc = await _capsules
          .doc(id)
          .get(const GetOptions(source: Source.cache));
      final data = doc.data();
      return data == null ? null : FirestoreMappers.capsule(doc.id, data);
    } on Object {
      // Not on the phone.
      return null;
    }
  }

  @override
  String newCapsuleId() => _capsules.doc().id;

  @override
  Future<Capsule> create(CapsuleDraft draft) async {
    final id = draft.id;
    final doc = id == null ? _capsules.doc() : _capsules.doc(id);
    if (id != null) {
      // A retry after an attempt whose answer was lost: done already.
      final existing = await doc.get();
      final data = existing.data();
      if (data != null) return FirestoreMappers.capsule(doc.id, data);
    }
    // An attempt that the app gave up on (no connection: the capsule went to
    // the outbox) must not keep uploading for the default 10 minutes.
    _storage.setMaxUploadRetryTime(const Duration(seconds: 45));
    final imageRef = _imageRef(draft.ownerId, doc.id);
    final bytes = await _processor.capsuleJpegFromFile(
      draft.imagePath,
      // From the sensor's full size (camera rework).
      maxDimension: draft.highQuality ? 2560 : 2048,
      quality: draft.highQuality ? 90 : 88,
    );
    await imageRef.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
    final imageUrl = await imageRef.getDownloadURL();
    // A loop capsule: its frames too, smaller than the photo (they are
    // shown at card size), all at once.
    final framePaths = draft.framePaths.take(maxFrames).toList();
    final frameRefs = framePaths.length > 1
        ? [
            for (var i = 0; i < framePaths.length; i++)
              _frameRef(draft.ownerId, doc.id, i),
          ]
        : const <Reference>[];
    var frameUrls = const <String>[];
    // Not open at once: its photo and words are kept apart (capsule v3 B3).
    var sealed = draft.sealedAt(DateTime.now());
    // A small copy for lists, chats and the map card: the square the
    // capsule shows (capsule v3 Adjust; the middle one by default). Rules
    // deployed before it refuse it: the capsule is then saved without one.
    final thumbRef = _thumbRef(draft.ownerId, doc.id);
    String? thumbUrl;
    try {
      final crop = draft.crop;
      final thumb = await _processor.capsuleSquareJpegFromFile(
        draft.imagePath,
        size: thumbSize,
        crop: crop == null
            ? null
            : (x: crop.x, y: crop.y, w: crop.w, h: crop.h),
      );
      await thumbRef.putData(
        thumb,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      thumbUrl = await thumbRef.getDownloadURL();
    } catch (e) {
      AppLogger.warning('No thumbnail for the capsule', error: e);
    }
    try {
      frameUrls = await Future.wait([
        for (var i = 0; i < frameRefs.length; i++)
          () async {
            final frame = await _processor.capsuleJpegFromFile(
              framePaths[i],
              maxDimension: 1080,
              quality: 80,
            );
            await frameRefs[i].putData(
              frame,
              SettableMetadata(contentType: 'image/jpeg'),
            );
            return frameRefs[i].getDownloadURL();
          }(),
      ]);
      if (sealed) {
        sealed = await _setSealed(
          doc,
          draft,
          imageUrl: imageUrl,
          frameUrls: frameUrls,
          thumbUrl: thumbUrl,
        );
      } else {
        await _setNew(
          doc,
          FirestoreMappers.newCapsule(
            draft,
            imageUrl: imageUrl,
            frameUrls: frameUrls,
            thumbUrl: thumbUrl,
          ),
        );
      }
    } catch (_) {
      // Do not leave orphaned images behind.
      await Future.wait([
        _deleteImage(imageRef),
        if (thumbUrl != null) _deleteImage(thumbRef),
        ...frameRefs.map(_deleteImage),
      ]);
      rethrow;
    }
    final whole = Capsule(
      id: doc.id,
      ownerId: draft.ownerId,
      title: draft.title,
      description: draft.description,
      imageUrl: imageUrl,
      thumbUrl: thumbUrl,
      location: draft.location,
      privacy: draft.privacy,
      color: draft.color,
      createdAt: DateTime.now(),
      openAt: draft.openAt,
      isScheduled: draft.openAt != null,
      sharedWith: [
        if (draft.recipientId != null) ...[draft.ownerId, draft.recipientId!],
      ],
      capturedAt: draft.capturedAt,
      utcOffsetMinutes: draft.utcOffsetMinutes,
      showAuthor: draft.showAuthor,
      // Asked, not co-authors yet: each becomes one by accepting.
      coAuthors: const [],
      allowComments: draft.allowComments,
      allowReactions: draft.allowReactions,
      locationPrecision: draft.locationPrecision,
      placeName: draft.placeName,
      frames: frameUrls,
      frameDelayMs: draft.frameDelayMs,
      crop: draft.crop,
      openWhere: draft.openWhere,
    );
    // Sealed: as the server keeps it, without its photo and words.
    if (!sealed) return whole;
    return Capsule(
      id: whole.id,
      ownerId: whole.ownerId,
      title: whole.title,
      location: whole.location,
      privacy: whole.privacy,
      color: whole.color,
      createdAt: whole.createdAt,
      openAt: whole.openAt,
      isScheduled: whole.isScheduled,
      sharedWith: whole.sharedWith,
      capturedAt: whole.capturedAt,
      utcOffsetMinutes: whole.utcOffsetMinutes,
      showAuthor: whole.showAuthor,
      coAuthors: whole.coAuthors,
      allowComments: whole.allowComments,
      allowReactions: whole.allowReactions,
      locationPrecision: whole.locationPrecision,
      placeName: whole.placeName,
      frameDelayMs: whole.frameDelayMs,
      crop: whole.crop,
      openWhere: whole.openWhere,
      sealed: true,
    );
  }

  /// The capsule and its sealed part in one batch. Rules from before the
  /// locks refuse it: a dated capsule is then written whole (as before),
  /// a place capsule cannot be. Returns whether it went sealed.
  Future<bool> _setSealed(
    DocumentReference<Map<String, dynamic>> doc,
    CapsuleDraft draft, {
    required String imageUrl,
    required List<String> frameUrls,
    required String? thumbUrl,
  }) async {
    final batch = _db.batch()
      ..set(
        doc,
        FirestoreMappers.newCapsule(
          draft,
          imageUrl: imageUrl,
          frameUrls: frameUrls,
          thumbUrl: thumbUrl,
          sealed: true,
        ),
      )
      ..set(
        doc.collection(FirestorePaths.sealed).doc(FirestorePaths.sealedContent),
        FirestoreMappers.sealedContent(
          draft,
          imageUrl: imageUrl,
          frameUrls: frameUrls,
          thumbUrl: thumbUrl,
        ),
      );
    try {
      await batch.commit();
      return true;
    } on FirebaseException catch (e) {
      if (e.code != 'permission-denied') rethrow;
      if (draft.openWhere == OpenWhere.here) {
        throw const PlaceCapsulesUnavailable();
      }
      AppLogger.warning('Sealed capsule refused (older rules): written whole');
      await _setNew(
        doc,
        FirestoreMappers.newCapsule(
          draft,
          imageUrl: imageUrl,
          frameUrls: frameUrls,
          thumbUrl: thumbUrl,
        ),
      );
      return false;
    }
  }

  @override
  Future<CapsuleContent?> sealedContent(String capsuleId) async {
    final capsule = _capsules.doc(capsuleId);
    final part = await capsule
        .collection(FirestorePaths.sealed)
        .doc(FirestorePaths.sealedContent)
        .get();
    if (part.exists) return FirestoreMappers.capsuleContent(part.data());
    // Released since (functions/lib/locks.js): the capsule carries it again.
    return FirestoreMappers.capsuleContent((await capsule.get()).data());
  }

  @override
  Stream<Set<String>> watchUnlocked(String uid) => _db
      .collection(FirestorePaths.users)
      .doc(uid)
      .collection(FirestorePaths.unlocked)
      .snapshots()
      .map((s) => {for (final d in s.docs) d.id});

  @override
  Future<CapsuleContent?> unlockHere(
    String capsuleId,
    GeoPosition at, {
    double accuracy = 0,
  }) async {
    try {
      final result = await FirebaseFunctions.instance
          .httpsCallable('unlockCapsule')
          .call<Map<String, dynamic>>({
            'capsuleId': capsuleId,
            'lat': at.latitude,
            'lng': at.longitude,
            'accuracy': accuracy,
          });
      final content = result.data['content'];
      return content is Map
          ? FirestoreMappers.capsuleContent(Map<String, dynamic>.from(content))
          : null;
    } on FirebaseFunctionsException catch (e) {
      final details = e.details;
      final distance = details is Map && details['distance'] is num
          ? (details['distance'] as num).round()
          : null;
      throw CapsuleUnlockException(switch (e.code) {
        'out-of-range' => UnlockRefusal.tooFar,
        'failed-precondition' => UnlockRefusal.notYet,
        'not-found' => UnlockRefusal.notFound,
        'unavailable' || 'deadline-exceeded' => UnlockRefusal.offline,
        _ => UnlockRefusal.other,
      }, distance: distance);
    }
  }

  /// Rules deployed before the added capsule fields reject them: the capsule
  /// is then saved without the newest ones, and failing that without any,
  /// so the app may ship before the rules.
  Future<void> _setNew(
    DocumentReference<Map<String, dynamic>> doc,
    Map<String, dynamic> data,
  ) async {
    final tries = [
      data,
      FirestoreMappers.withoutLatest(data),
      FirestoreMappers.legacyCapsule(data),
    ];
    for (var i = 0; i < tries.length; i++) {
      // A shape no smaller than the last one would be refused again.
      if (i > 0 && tries[i].length == tries[i - 1].length) continue;
      try {
        await doc.set(tries[i]);
        return;
      } on FirebaseException catch (e) {
        if (e.code != 'permission-denied' || i == tries.length - 1) rethrow;
        AppLogger.warning('Capsule rejected with the added fields, retrying');
      }
    }
  }

  @override
  Future<void> delete(Iterable<Capsule> capsules) async {
    final list = capsules.toList();
    for (var i = 0; i < list.length; i += _batchSize) {
      final batch = _db.batch();
      for (final c in list.skip(i).take(_batchSize)) {
        batch.delete(_capsules.doc(c.id));
      }
      await batch.commit();
    }
    await Future.wait([
      for (final c in list) ...[
        _deleteImage(_imageRef(c.ownerId, c.id)),
        if (c.thumbUrl != null) _deleteImage(_thumbRef(c.ownerId, c.id)),
        for (var i = 0; i < c.frames.length && i < maxFrames; i++)
          _deleteImage(_frameRef(c.ownerId, c.id, i)),
      ],
    ]);
  }

  Future<void> _deleteImage(Reference ref) async {
    try {
      await ref.delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') {
        AppLogger.warning('Could not delete ${ref.fullPath}', error: e);
      }
    }
  }

  /// Emits the concatenation of the latest value of every stream once each
  /// has emitted at least once.
  static Stream<List<T>> _combineLatest<T>(List<Stream<List<T>>> streams) {
    if (streams.length == 1) return streams.first;
    late StreamController<List<T>> controller;
    final latest = List<List<T>?>.filled(streams.length, null);
    final subscriptions = <StreamSubscription<List<T>>>[];
    controller = StreamController<List<T>>(
      onListen: () {
        for (var i = 0; i < streams.length; i++) {
          subscriptions.add(
            streams[i].listen((value) {
              latest[i] = value;
              if (latest.every((l) => l != null)) {
                controller.add([for (final l in latest) ...l!]);
              }
            }, onError: controller.addError),
          );
        }
      },
      onCancel: () async {
        for (final s in subscriptions) {
          await s.cancel();
        }
        await controller.close();
      },
    );
    return controller.stream;
  }
}
