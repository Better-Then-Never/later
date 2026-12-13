import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:later/core/errors/app_failure.dart';
import 'package:later/data/models/app_notification.dart';
import 'package:later/data/models/capsule.dart';
import 'package:later/data/models/chat.dart';
import 'package:later/data/models/geo_position.dart';
import 'package:later/data/models/friend_request.dart';
import 'package:later/data/models/social.dart';
import 'package:later/data/models/user_profile.dart';
import 'package:later/data/models/world.dart';
import 'package:later/data/models/user_settings.dart';
import 'package:later/data/repositories/repositories.dart';

/// In-memory auth for controller tests.
class FakeAuthRepository implements AuthRepository {
  final _uid = StreamController<String?>.broadcast();
  String? _current;
  final Map<String, String> accounts = {}; // email -> password
  final Map<String, String> uidsByEmail = {};
  SocialSignInResult? googleResult;
  int signOuts = 0;

  /// Thrown by the next call of that name, once ("create", "reset",
  /// "verify", "displayName").
  final Map<String, Object> failNext = {};

  void _mayFail(String call) {
    final failure = failNext.remove(call);
    if (failure != null) throw failure;
  }

  final List<String> calls = [];

  void emit(String? uid) {
    _current = uid;
    _uid.add(uid);
  }

  @override
  Stream<String?> uidChanges() => seeded(() => _current, _uid.stream);

  @override
  String? get currentUid => _current;

  @override
  String? get currentEmail => _current == null
      ? null
      : uidsByEmail.entries.firstWhere((e) => e.value == _current).key;

  @override
  String? currentDisplayName;

  @override
  bool emailVerified = false;

  @override
  DateTime? accountCreatedAt;

  @override
  Future<void> sendEmailVerification() async {
    calls.add('verify');
    _mayFail('verify');
  }

  @override
  Future<bool> refreshEmailVerified() async => emailVerified;

  @override
  Future<void> signInWithEmail(String email, String password) async {
    calls.add('signIn:$email');
    if (accounts[email] != password) {
      throw const AuthFailure('Wrong email or password.');
    }
    emit(uidsByEmail[email]);
  }

  @override
  Future<String> createAccount(String email, String password) async {
    calls.add('create:$email');
    _mayFail('create');
    if (accounts.containsKey(email)) {
      throw const AuthFailure('The account already exists for that email.');
    }
    accounts[email] = password;
    final uid = 'uid-${accounts.length}';
    uidsByEmail[email] = uid;
    emit(uid);
    return uid;
  }

  @override
  Future<SocialSignInResult?> signInWithGoogle() async {
    final result = googleResult;
    if (result != null) {
      uidsByEmail[result.email] = result.uid;
      currentDisplayName = result.displayName;
      emit(result.uid);
    }
    return result;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    calls.add('reset:$email');
    _mayFail('reset');
  }

  @override
  Future<void> updateDisplayName(String name) async {
    _mayFail('displayName');
    currentDisplayName = name;
  }

  @override
  Future<void> signOut() async {
    signOuts++;
    emit(null);
  }

  @override
  bool hasPassword = true;

  @override
  bool hasGoogle = false;

  /// What the Google picker does on re-authentication: null = cancelled.
  bool? googleReauth = true;

  @override
  Future<bool> reauthenticate({String? password}) async {
    calls.add('reauth');
    if (password == null) return googleReauth ?? false;
    final email = currentEmail;
    if (email == null || accounts[email] != password) {
      throw const AuthFailure('Wrong password.');
    }
    return true;
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    calls.add('password');
    accounts[currentEmail!] = newPassword;
  }

  @override
  Future<void> requestEmailChange(String newEmail) async =>
      calls.add('email:$newEmail');

  @override
  Future<void> deleteAccount() async {
    calls.add('delete');
    final email = currentEmail;
    if (email != null) {
      accounts.remove(email);
      uidsByEmail.remove(email);
    }
    emit(null);
  }
}

/// In-memory settings documents.
class FakeSettingsRepository implements SettingsRepository {
  final Map<String, UserSettings> docs = {};
  final _changes = StreamController<String>.broadcast();
  bool failWrites = false;

  @override
  Stream<UserSettings> watch(String uid) => seeded(
    () => docs[uid] ?? const UserSettings(),
    _changes.stream
        .where((u) => u == uid)
        .map((_) => docs[uid] ?? const UserSettings()),
  );

  void _check() {
    if (failWrites) {
      throw const PermissionFailure('denied');
    }
  }

  @override
  Future<void> saveNotifications(
    String uid,
    NotificationSettings settings,
  ) async {
    _check();
    docs[uid] = (docs[uid] ?? const UserSettings()).copyWith(
      notifications: settings,
    );
    _changes.add(uid);
  }

  @override
  Future<void> savePrivacy(String uid, PrivacySettings privacy) async {
    _check();
    docs[uid] = (docs[uid] ?? const UserSettings()).copyWith(privacy: privacy);
    _changes.add(uid);
  }

  @override
  Future<void> saveLanguage(String uid, String languageCode) async {
    _check();
    docs[uid] = (docs[uid] ?? const UserSettings()).copyWith(
      language: languageCode,
    );
    _changes.add(uid);
  }

  @override
  Future<void> setChatMuted(
    String uid,
    String chatId, {
    required bool muted,
  }) async {
    _check();
    final current = docs[uid] ?? const UserSettings();
    docs[uid] = current.copyWith(
      mutedChats: muted
          ? {...current.mutedChats, chatId}
          : ({...current.mutedChats}..remove(chatId)),
    );
    _changes.add(uid);
  }

  @override
  Future<void> setPinnedFriends(String uid, List<String> friends) async {
    _check();
    final current = docs[uid] ?? const UserSettings();
    docs[uid] = current.copyWith(pinnedFriends: friends);
    _changes.add(uid);
  }

  @override
  Future<void> setChatPinned(
    String uid,
    String chatId, {
    required bool pinned,
  }) async {
    _check();
    final current = docs[uid] ?? const UserSettings();
    docs[uid] = current.copyWith(
      pinnedChats: pinned
          ? [...current.pinnedChats.where((c) => c != chatId), chatId]
          : ([...current.pinnedChats]..remove(chatId)),
    );
    _changes.add(uid);
  }
}

class FakeUserRepository implements UserRepository {
  final Map<String, UserProfile> profiles = {};
  final Set<String> takenUsernames = {};
  final _changes = StreamController<String>.broadcast();

  @override
  Stream<UserProfile?> watchProfile(String uid) =>
      seeded(() => profiles[uid], _changes.stream.where((id) => id == uid));

  void put(UserProfile p) {
    profiles[p.uid] = p;
    _changes.add(p.uid);
  }

  @override
  Future<UserProfile?> getProfile(String uid) async => profiles[uid];

  int getProfilesCalls = 0;

  @override
  Future<Map<String, UserProfile>> getProfiles(Iterable<String> uids) async {
    getProfilesCalls++;
    return {
      for (final id in uids)
        if (profiles[id] != null) id: profiles[id]!,
    };
  }

  @override
  Future<bool> isUsernameTaken(String username) async =>
      takenUsernames.contains(username);

  @override
  Future<String?> uidOfUsername(String username) async {
    for (final p in profiles.values) {
      if (p.username == username) return p.uid;
    }
    return null;
  }

  @override
  Future<void> createProfile({
    required String uid,
    required String name,
    required String username,
  }) async {
    if (takenUsernames.contains(username)) {
      throw const ValidationFailure('Username already taken');
    }
    takenUsernames.add(username);
    put(UserProfile(uid: uid, name: name, username: username));
  }

  @override
  Future<void> updateName(String uid, String name) async {
    final p = profiles[uid]!;
    put(UserProfile(uid: uid, name: name, username: p.username));
  }

  @override
  Future<void> changeUsername(String uid, String newUsername) async {
    if (takenUsernames.contains(newUsername)) {
      throw const ValidationFailure('Username already taken');
    }
    final p = profiles[uid]!;
    takenUsernames
      ..remove(p.username)
      ..add(newUsername);
    put(UserProfile(uid: uid, name: p.name, username: newUsername));
  }

  @override
  Future<List<UserProfile>> searchByUsername(
    String prefix, {
    int limit = 20,
  }) async => profiles.values
      .where((p) => p.username.startsWith(prefix))
      .take(limit)
      .toList();

  @override
  Future<void> setShowAchievements(String uid, bool show) async =>
      put(profiles[uid]!.copyWith(showAchievements: show));

  @override
  Future<void> setAbout(String uid, String about) async =>
      put(profiles[uid]!.copyWith(about: about));

  @override
  Future<void> setStamp(String uid, ProfileStampStyle stamp) async =>
      put(profiles[uid]!.copyWith(stamp: stamp));

  @override
  Future<void> setHomeTown(String uid, String town) async =>
      put(profiles[uid]!.copyWith(homeTown: town));

  /// Lower-case names people are found by (`nameLower`).
  final Map<String, String> searchNames = {};

  @override
  Future<void> setSearchName(String uid, String? lowerCaseName) async {
    lowerCaseName == null
        ? searchNames.remove(uid)
        : searchNames[uid] = lowerCaseName;
    final p = profiles[uid]!;
    put(
      UserProfile(
        uid: uid,
        name: p.name,
        username: p.username,
        friends: p.friends,
        favorites: p.favorites,
        showAchievements: p.showAchievements,
        about: p.about,
        searchName: lowerCaseName,
        stamp: p.stamp,
        homeTown: p.homeTown,
      ),
    );
  }

  @override
  Future<List<UserProfile>> searchByName(
    String prefix, {
    int limit = 20,
  }) async => [
    for (final e in searchNames.entries)
      if (prefix.isNotEmpty && e.value.startsWith(prefix)) profiles[e.key]!,
  ].take(limit).toList();

  @override
  Future<void> setFavorite(String uid, String capsuleId, bool favorite) async {
    final p = profiles[uid]!;
    final favorites = {...p.favorites};
    favorite ? favorites.add(capsuleId) : favorites.remove(capsuleId);
    put(
      UserProfile(
        uid: uid,
        name: p.name,
        username: p.username,
        friends: p.friends,
        favorites: favorites,
      ),
    );
  }
}

class FakeNotificationRepository implements NotificationRepository {
  final Map<String, List<AppNotification>> byUser = {};
  final _changes = StreamController<String>.broadcast();
  final List<String> calls = [];

  void put(String uid, List<AppNotification> list) {
    byUser[uid] = list;
    _changes.add(uid);
  }

  @override
  Stream<List<AppNotification>> watch(String uid, {int limit = 100}) => seeded(
    () => byUser[uid] ?? const <AppNotification>[],
    _changes.stream.where((id) => id == uid),
  );

  @override
  Future<void> markRead(String uid, Iterable<String> ids) async {
    calls.add('markRead:${ids.join(',')}');
    put(uid, [
      for (final n in byUser[uid] ?? <AppNotification>[])
        ids.contains(n.id) ? n.markedRead() : n,
    ]);
  }

  @override
  Future<void> delete(String uid, Iterable<String> ids) async {
    calls.add('delete:${ids.join(',')}');
    put(uid, [
      for (final n in byUser[uid] ?? <AppNotification>[])
        if (!ids.contains(n.id)) n,
    ]);
  }

  @override
  Future<void> createFollowNotification({
    required String targetUid,
    required String fromUid,
    required String fromUserName,
  }) async => calls.add('follow:$fromUid->$targetUid');
}

class FakePushTokenRepository implements PushTokenRepository {
  final Map<String, Set<String>> tokens = {};

  @override
  Future<void> saveToken(String uid, String token, String platform) async =>
      (tokens[uid] ??= {}).add(token);

  @override
  Future<void> deleteToken(String uid, String token) async =>
      tokens[uid]?.remove(token);
}

class FakeFriendsRepository implements FriendsRepository {
  final _requests = <String, FriendRequest>{};
  final _changes = StreamController<void>.broadcast();
  final List<String> calls = [];

  void _notify() => _changes.add(null);

  Stream<List<FriendRequest>> _watch(bool Function(FriendRequest) where) =>
      seeded(() => _requests.values.where(where).toList(), _changes.stream);

  @override
  Stream<List<FriendRequest>> watchOutgoingPending(String uid) => _watch(
    (r) => r.fromUserId == uid && r.status == FriendRequestStatus.pending,
  );

  @override
  Stream<List<FriendRequest>> watchIncomingPending(String uid) => _watch(
    (r) => r.toUserId == uid && r.status == FriendRequestStatus.pending,
  );

  @override
  Future<void> sendRequest({required String from, required String to}) async {
    calls.add('send:$from->$to');
    _requests[FriendRequest.idFor(from, to)] = FriendRequest(
      fromUserId: from,
      toUserId: to,
      status: FriendRequestStatus.pending,
    );
    _notify();
  }

  @override
  Future<void> cancelRequest({required String from, required String to}) async {
    calls.add('cancel:$from->$to');
    _requests.remove(FriendRequest.idFor(from, to));
    _notify();
  }

  @override
  Future<void> acceptRequest({required String from, required String to}) async {
    calls.add('accept:$from->$to');
    _requests[FriendRequest.idFor(from, to)] = FriendRequest(
      fromUserId: from,
      toUserId: to,
      status: FriendRequestStatus.accepted,
    );
    _notify();
  }

  @override
  Future<void> rejectRequest({required String from, required String to}) async {
    calls.add('reject:$from->$to');
    _requests.remove(FriendRequest.idFor(from, to));
    _notify();
  }

  @override
  Future<void> removeFriend({
    required String me,
    required String friend,
  }) async => calls.add('remove:$me-$friend');

  /// "me>target" pairs, in the order the follows were made.
  final Set<String> following = {};

  /// Following and unfollowing fail (no connection).
  bool failFollows = false;

  @override
  Future<bool> isFollowing({
    required String me,
    required String target,
  }) async => following.contains('$me>$target');

  @override
  Future<void> follow({
    required String me,
    required String target,
    required String myUsername,
  }) async {
    if (failFollows) throw StateError('follow failed');
    following.add('$me>$target');
    _notify();
  }

  @override
  Future<void> unfollow({required String me, required String target}) async {
    if (failFollows) throw StateError('unfollow failed');
    following.remove('$me>$target');
    _notify();
  }

  /// The other side of the pairs [where] picks, newest first.
  List<String> _followList(
    bool Function(String pair) where,
    String Function(String pair) other,
  ) => [
    for (final pair in following.toList().reversed)
      if (where(pair)) other(pair),
  ];

  @override
  Stream<List<String>> watchFollowers(String uid) => seeded(
    () => _followList(
      (p) => p.endsWith('>$uid'),
      (p) => p.substring(0, p.length - uid.length - 1),
    ),
    _changes.stream,
  );

  @override
  Stream<List<String>> watchFollowing(String uid) => seeded(
    () => _followList(
      (p) => p.startsWith('$uid>'),
      (p) => p.substring(uid.length + 1),
    ),
    _changes.stream,
  );

  /// "uid>other" pairs: uid blocked other.
  final Set<String> blocks = {};

  @override
  Stream<Set<String>> watchBlocked(String uid) => seeded(
    () => {
      for (final b in blocks)
        if (b.startsWith('$uid>')) b.substring(uid.length + 1),
    },
    _changes.stream,
  );

  @override
  Future<void> block({required String me, required String other}) async {
    blocks.add('$me>$other');
    _notify();
  }

  @override
  Future<void> unblock({required String me, required String other}) async {
    blocks.remove('$me>$other');
    _notify();
  }

  @override
  Future<bool> isBlockedBy({required String me, required String other}) async =>
      blocks.contains('$other>$me');
}

/// In-memory chats. [failSends] makes every send throw.
class FakeChatRepository implements ChatRepository {
  final _changes = StreamController<void>.broadcast();
  final Map<String, List<ChatMessage>> messages = {};
  final Map<String, Chat> chats = {};
  final List<String> calls = [];
  bool failSends = false;

  /// Photo uploads fail (no connection).
  bool failUploads = false;

  /// Typing hints by "chatId/uid": when, or null once stopped.
  final Map<String, DateTime?> typing = {};
  final _typingChanges = StreamController<void>.broadcast();

  /// [uid]'s typing hint in [chatId] as their app would write it.
  void hint(String chatId, String uid, DateTime? at) {
    typing['$chatId/$uid'] = at;
    _typingChanges.add(null);
  }

  @override
  Future<void> setTyping(
    String chatId,
    String uid, {
    required bool typing,
  }) async {
    calls.add('typing:$chatId:$uid:$typing');
    hint(chatId, uid, typing ? now : null);
  }

  @override
  Stream<Map<String, DateTime>> watchTyping(String chatId) => seeded(
    () => {
      for (final e in typing.entries)
        if (e.key.startsWith('$chatId/') && e.value != null)
          e.key.substring(chatId.length + 1): e.value!,
    },
    _typingChanges.stream,
  );

  /// Groups by id. Invited people join at once (as the server would for
  /// friends) unless their uid is in [refusedInvites].
  final Map<String, Chat> groups = {};
  final Set<String> refusedInvites = {};
  int _groupIds = 0;

  Chat _group(String id) => groups[id] ?? (throw StateError('no group $id'));

  void _putGroup(Chat g) {
    groups[g.id] = g;
    _notify();
  }

  Chat _copyGroup(
    Chat g, {
    List<String>? members,
    String? name,
    String? lastMessage,
    String? lastSenderId,
    Map<String, DateTime>? lastReadAt,
    bool touch = false,
  }) => Chat(
    id: g.id,
    members: members ?? g.members,
    name: name ?? g.name,
    lastMessage: lastMessage ?? g.lastMessage,
    lastUpdated: touch ? now : g.lastUpdated,
    lastSenderId: lastSenderId ?? g.lastSenderId,
    lastReadAt: lastReadAt ?? g.lastReadAt,
  );

  @override
  Stream<List<Chat>> watchGroups(String uid) => seeded(
    () => groups.values.where((g) => g.members.contains(uid)).toList(),
    _changes.stream,
  );

  @override
  Future<String> createGroup({
    required String creator,
    required String name,
    required List<String> invitees,
  }) async {
    calls.add('group:$creator:$name:${invitees.join(',')}');
    if (failSends) throw StateError('create failed');
    final id = 'g_group${_groupIds++}abcdef';
    _putGroup(Chat(id: id, members: [creator], name: name, lastUpdated: now));
    await inviteToGroup(id, by: creator, invitees: invitees);
    return id;
  }

  @override
  Future<void> inviteToGroup(
    String groupId, {
    required String by,
    required List<String> invitees,
  }) async {
    calls.add('invite:$groupId:$by:${invitees.join(',')}');
    final g = _group(groupId);
    _putGroup(
      _copyGroup(
        g,
        members: [
          ...g.members,
          for (final uid in invitees)
            if (!g.members.contains(uid) && !refusedInvites.contains(uid)) uid,
        ],
      ),
    );
  }

  @override
  Future<void> renameGroup(String groupId, String name) async {
    calls.add('rename:$groupId:$name');
    _putGroup(_copyGroup(_group(groupId), name: name));
  }

  @override
  Future<void> leaveGroup(String groupId, String uid) async {
    calls.add('leave:$groupId:$uid');
    final g = _group(groupId);
    _putGroup(
      _copyGroup(
        g,
        members: [...g.members]..remove(uid),
        lastReadAt: {...g.lastReadAt}..remove(uid),
      ),
    );
  }

  @override
  Future<void> markGroupRead(String groupId, String uid) async {
    calls.add('groupread:$groupId:$uid');
    final g = _group(groupId);
    _putGroup(_copyGroup(g, lastReadAt: {...g.lastReadAt, uid: now}));
  }

  @override
  Future<void> sendToGroup({
    required String groupId,
    required String from,
    required String text,
    required String messageId,
    MessageReply? replyTo,
    bool forwarded = false,
  }) async {
    calls.add('grouptext:$groupId:$from:$text');
    if (failSends) throw StateError('send failed');
    final g = _group(groupId);
    if (!g.members.contains(from)) throw StateError('not a member');
    final list = messages[groupId] ??= [];
    if (list.any((m) => m.id == messageId)) return;
    list.add(
      ChatMessage(
        id: messageId,
        senderId: from,
        text: text,
        sentAt: now,
        replyTo: replyTo,
        forwarded: forwarded,
      ),
    );
    _putGroup(
      _copyGroup(g, lastMessage: text, lastSenderId: from, touch: true),
    );
  }

  /// Clock used for message times and read receipts.
  DateTime now = DateTime(2026, 10, 16, 12);
  int _ids = 0;

  void _notify() => _changes.add(null);

  @override
  Stream<List<Chat>> watchChats(String uid) => seeded(
    () => chats.values
        .where((c) => c.participants.contains(uid) && c.hasMessages)
        .toList(),
    _changes.stream,
  );

  @override
  Stream<List<ChatMessage>> watchMessages(String chatId, {int limit = 50}) =>
      seeded(() {
        final all = messages[chatId] ?? const <ChatMessage>[];
        return List.of(all.skip(all.length > limit ? all.length - limit : 0));
      }, _changes.stream);

  @override
  String newMessageId(String chatId) => 'm${_ids++}';

  void _add(String from, String to, ChatMessage message) {
    if (failSends) throw StateError('send failed');
    final chatId = Chat.idBetween(from, to);
    final list = messages[chatId] ??= [];
    if (list.any((m) => m.id == message.id)) return; // already arrived
    list.add(message);
    final old = chats[chatId];
    chats[chatId] = Chat(
      id: chatId,
      participants: [from, to],
      lastMessage: message.text,
      lastUpdated: now,
      lastSenderId: from,
      unreadCounts: {...?old?.unreadCounts, to: (old?.unreadFor(to) ?? 0) + 1},
      lastReadAt: old?.lastReadAt ?? const {},
    );
    _notify();
  }

  @override
  Future<void> sendText({
    required String from,
    required String to,
    required String text,
    required String messageId,
    MessageReply? replyTo,
    bool forwarded = false,
    MessageCapsuleRef? capsuleRef,
  }) async {
    calls.add(forwarded ? 'forward:$from->$to:$text' : 'text:$from->$to:$text');
    _add(
      from,
      to,
      ChatMessage(
        id: messageId,
        senderId: from,
        text: text,
        sentAt: now,
        replyTo: replyTo,
        forwarded: forwarded,
        capsuleRef: capsuleRef,
      ),
    );
  }

  @override
  Future<ChatPhoto> uploadPhoto({
    required String from,
    required String to,
    required String messageId,
    required String localPath,
  }) async {
    calls.add('upload:$messageId:$localPath');
    if (failUploads) throw StateError('upload failed');
    final path = 'chats/${Chat.idBetween(from, to)}/$from/$messageId.jpg';
    return ChatPhoto(
      url: 'https://storage.test/$path',
      path: path,
      width: 1200,
      height: 1600,
    );
  }

  @override
  Future<void> sendPhoto({
    required String from,
    required String to,
    required String messageId,
    required ChatPhoto photo,
    String caption = '',
    MessageReply? replyTo,
  }) async {
    calls.add('photo:$from->$to:${photo.path}:$caption');
    _add(
      from,
      to,
      ChatMessage(
        id: messageId,
        senderId: from,
        text: caption.trim().isEmpty ? ChatMessage.photoSign : caption.trim(),
        sentAt: now,
        type: ChatMessageType.image,
        replyTo: replyTo,
      ).withPhoto(photo),
    );
  }

  @override
  Future<ChatAudio> uploadVoice({
    required String from,
    required String to,
    required String messageId,
    required String localPath,
  }) async {
    calls.add('uploadvoice:$messageId:$localPath');
    if (failUploads) throw StateError('upload failed');
    final path = 'chats/${Chat.idBetween(from, to)}/$from/$messageId.m4a';
    return ChatAudio(url: 'https://storage.test/$path', path: path);
  }

  @override
  Future<void> sendVoice({
    required String from,
    required String to,
    required String messageId,
    required ChatAudio audio,
    required int durationMs,
    required List<int> waveform,
    MessageReply? replyTo,
  }) async {
    calls.add('voice:$from->$to:${audio.path}:$durationMs');
    _add(
      from,
      to,
      ChatMessage(
        id: messageId,
        senderId: from,
        text: ChatMessage.voiceSign,
        sentAt: now,
        type: ChatMessageType.voice,
        durationMs: durationMs,
        waveform: waveform,
        replyTo: replyTo,
      ).withAudio(audio),
    );
  }

  @override
  Future<void> sendCapsule({
    required String from,
    required String to,
    required Capsule capsule,
  }) async {
    calls.add('capsule:$from->$to:${capsule.id}');
    _add(
      from,
      to,
      ChatMessage(
        id: 'capsule_${capsule.id}',
        senderId: from,
        text: capsule.title,
        sentAt: now,
        type: ChatMessageType.capsule,
        capsuleId: capsule.id,
        imageUrl: capsule.imageUrl,
      ),
    );
  }

  @override
  Future<void> markRead(
    String chatId, {
    required String reader,
    bool receipt = true,
  }) async {
    calls.add(receipt ? 'read:$chatId:$reader' : 'unread0:$chatId:$reader');
    final chat = chats[chatId];
    if (chat == null) return;
    chats[chatId] = Chat(
      id: chat.id,
      participants: chat.participants,
      lastMessage: chat.lastMessage,
      lastUpdated: chat.lastUpdated,
      lastSenderId: chat.lastSenderId,
      unreadCounts: {...chat.unreadCounts, reader: 0},
      lastReadAt: receipt ? {...chat.lastReadAt, reader: now} : chat.lastReadAt,
    );
    _notify();
  }

  @override
  Future<void> setMessageReaction(
    String chatId,
    String messageId, {
    required String uid,
    ReactionType? type,
  }) async {
    calls.add('react:$messageId:$uid:${type?.name}');
    if (failSends) throw StateError('react failed');
    final list = messages[chatId];
    final i = list?.indexWhere((m) => m.id == messageId) ?? -1;
    if (i < 0) return;
    list![i] = list[i].withReaction(uid, type);
    _notify();
  }

  @override
  Future<void> deleteMessage(
    String chatId,
    String messageId, {
    String? imagePath,
    String? unreadFor,
  }) async {
    calls.add(
      imagePath == null
          ? 'delete:$chatId:$messageId'
          : 'delete:$chatId:$messageId:$imagePath',
    );
    if (failSends) throw StateError('delete failed');
    final list = messages[chatId];
    if (list == null) return;
    final wasNewest = list.isNotEmpty && list.last.id == messageId;
    list.removeWhere((m) => m.id == messageId);
    final chat = chats[chatId];
    if (wasNewest && chat != null) {
      final previous = list.lastOrNull;
      chats[chatId] = Chat(
        id: chat.id,
        participants: chat.participants,
        lastMessage: previous?.text ?? '',
        lastUpdated: previous?.sentAt ?? now,
        lastSenderId: previous?.senderId ?? chat.lastSenderId,
        unreadCounts: chat.unreadCounts,
        lastReadAt: chat.lastReadAt,
      );
    }
    final after = chats[chatId];
    if (unreadFor != null && after != null && after.unreadFor(unreadFor) > 0) {
      chats[chatId] = Chat(
        id: after.id,
        participants: after.participants,
        lastMessage: after.lastMessage,
        lastUpdated: after.lastUpdated,
        lastSenderId: after.lastSenderId,
        unreadCounts: {
          ...after.unreadCounts,
          unreadFor: after.unreadFor(unreadFor) - 1,
        },
        lastReadAt: after.lastReadAt,
      );
    }
    _notify();
  }

  @override
  Future<void> clearHistory(String chatId) async {
    calls.add('clear:$chatId');
    messages.remove(chatId);
    final chat = chats[chatId];
    if (chat != null) {
      chats[chatId] = Chat(id: chat.id, participants: chat.participants);
    }
    _notify();
  }
}

class FakeCapsuleRepository implements CapsuleRepository {
  final _own = StreamController<List<Capsule>>.broadcast();
  List<Capsule> own = [];
  final List<CapsuleDraft> created = [];
  final List<String> deleted = [];

  void emitOwn(List<Capsule> list) {
    own = list;
    _own.add(list);
  }

  @override
  Stream<List<Capsule>> watchOwn(String uid) => seeded(() => own, _own.stream);

  Capsule? byId;

  @override
  Future<Capsule?> getById(String id) async => byId?.id == id ? byId : null;

  final _byIdChanges = StreamController<void>.broadcast();

  /// Replaces [byId] and tells [watchById] listeners.
  void emitById(Capsule? capsule) {
    byId = capsule;
    _byIdChanges.add(null);
  }

  @override
  Stream<Capsule?> watchById(String id) =>
      seeded(() => byId?.id == id ? byId : null, _byIdChanges.stream);

  /// Capsules of other users, for [sharedBy].
  List<Capsule> others = [];

  @override
  Future<List<Capsule>> sharedBy(String ownerId, {int limit = 30}) async => [
    for (final c in others)
      if (c.ownerId == ownerId && c.privacy != CapsulePrivacy.private) c,
  ];

  @override
  Stream<List<Capsule>> watchFriends(List<String> friendIds) =>
      Stream.value(const []);

  @override
  Stream<List<Capsule>> watchPublicInBand(
    double minLat,
    double maxLat, {
    int limit = 300,
  }) => Stream.value(const []);

  // The map's sync: driven by the test.
  final friendsSince = StreamController<List<Capsule>>.broadcast();
  final publicSince = StreamController<List<Capsule>>.broadcast();
  final deletionsSince = StreamController<List<CapsuleDeletion>>.broadcast();

  /// What each sync query was asked for: its cursor, and the friends.
  final sinceAsked = <String, DateTime>{};
  List<String>? friendsSinceIds;

  @override
  Stream<List<Capsule>> watchFriendsSince(
    List<String> friendIds,
    DateTime after, {
    int limit = 500,
  }) {
    sinceAsked['friends'] = after;
    friendsSinceIds = friendIds;
    return friendsSince.stream;
  }

  @override
  Stream<List<Capsule>> watchPublicSince(DateTime after, {int limit = 500}) {
    sinceAsked['public'] = after;
    return publicSince.stream;
  }

  @override
  Stream<List<CapsuleDeletion>> watchDeletionsSince(
    List<String> friendIds,
    DateTime after, {
    int limit = 500,
  }) {
    sinceAsked['deletions'] = after;
    return deletionsSince.stream;
  }

  /// The phone's copy, for [getCachedById].
  final cached = <String, Capsule>{};

  @override
  Future<Capsule?> getCachedById(String id) async => cached[id];

  Future<void> closeSync() async {
    await friendsSince.close();
    await publicSince.close();
    await deletionsSince.close();
  }

  var _ids = 0;

  /// The next creates fail like an upload without network.
  bool offline = false;

  /// The next creates are refused by the server (rules).
  bool refuse = false;

  /// Every create call, including failed ones.
  int attempts = 0;

  @override
  String newCapsuleId() => 'cap-${++_ids}';

  /// Sealed parts by capsule id, and what reading one may throw.
  final Map<String, CapsuleContent> sealedParts = {};
  Object? sealedError;
  int sealedReads = 0;

  @override
  Future<CapsuleContent?> sealedContent(String capsuleId) async {
    sealedReads++;
    if (sealedError case final error?) throw error;
    return sealedParts[capsuleId];
  }

  final _unlockedWatchers = <StreamController<Set<String>>>[];
  Set<String> unlocked = {};

  /// Sets the place capsules the user opened there, as the server would.
  void setUnlocked(Set<String> ids) {
    unlocked = ids;
    for (final w in _unlockedWatchers) {
      w.add(ids);
    }
  }

  @override
  Stream<Set<String>> watchUnlocked(String uid) {
    late final StreamController<Set<String>> watcher;
    watcher = StreamController<Set<String>>(
      onListen: () {
        watcher.add(unlocked);
        _unlockedWatchers.add(watcher);
      },
      onCancel: () => _unlockedWatchers.remove(watcher),
    );
    return watcher.stream;
  }

  /// What the next unlock throws (null: it opens).
  CapsuleUnlockException? refuseUnlock;
  final List<(String, GeoPosition)> unlocks = [];

  @override
  Future<CapsuleContent?> unlockHere(
    String capsuleId,
    GeoPosition at, {
    double accuracy = 0,
  }) async {
    unlocks.add((capsuleId, at));
    if (refuseUnlock case final refusal?) throw refusal;
    setUnlocked({...unlocked, capsuleId});
    return sealedParts[capsuleId];
  }

  @override
  Future<Capsule> create(CapsuleDraft draft) async {
    attempts++;
    if (offline) throw const SocketException('offline');
    if (refuse) throw StateError('permission-denied');
    final id = draft.id;
    if (id != null && created.any((d) => d.id == id)) {
      return Capsule(
        id: id,
        ownerId: draft.ownerId,
        title: draft.title,
        privacy: draft.privacy,
        color: draft.color,
      );
    }
    created.add(draft);
    return Capsule(
      id: id ?? 'new-${created.length}',
      ownerId: draft.ownerId,
      title: draft.title,
      privacy: draft.privacy,
      color: draft.color,
    );
  }

  @override
  Future<void> delete(Iterable<Capsule> capsules) async =>
      deleted.addAll(capsules.map((c) => c.id));

  final _coAuthored = StreamController<List<Capsule>>.broadcast();
  List<Capsule> coAuthored = [];

  /// (capsule id, uid) of every leave.
  final List<(String, String)> left = [];

  void emitCoAuthored(List<Capsule> list) {
    coAuthored = list;
    _coAuthored.add(list);
  }

  @override
  Stream<List<Capsule>> watchCoAuthored(String uid) =>
      seeded(() => coAuthored, _coAuthored.stream);

  /// Where each (capsule, uid) stands with a co-author request.
  final Map<(String, String), CoAuthorAsk> asks = {};

  @override
  Future<CoAuthorAsk> coAuthorAsk(String capsuleId, String uid) async =>
      asks[(capsuleId, uid)] ?? CoAuthorAsk.none;

  @override
  Future<void> answerCoAuthorAsk(
    String capsuleId,
    String uid, {
    required bool accept,
  }) async {
    asks[(capsuleId, uid)] = accept ? CoAuthorAsk.coAuthor : CoAuthorAsk.none;
  }

  @override
  Future<void> leaveCoAuthors(String capsuleId, String uid) async {
    left.add((capsuleId, uid));
    emitCoAuthored([
      for (final c in coAuthored)
        if (c.id != capsuleId) c,
    ]);
  }
}

/// In-memory reactions, comments, reports, achievements and announcements.
class FakeSocialRepository implements SocialRepository {
  final Map<String, Map<String, ReactionType>> reactions = {};
  final Map<String, List<CapsuleComment>> comments = {};
  final Map<String, List<UnlockedAchievement>> achievements = {};
  List<Announcement> announcements = [];
  final List<Map<String, Object?>> reports = [];
  final _changes = StreamController<void>.broadcast();
  bool failWrites = false;
  var _ids = 0;

  void changed() => _changes.add(null);

  void _check() {
    if (failWrites) throw const PermissionFailure('denied');
  }

  @override
  Stream<List<CapsuleReaction>> watchReactions(
    String capsuleId, {
    int limit = 100,
  }) => seeded(
    () => [
      for (final e in (reactions[capsuleId] ?? const {}).entries)
        CapsuleReaction(uid: e.key, type: e.value),
    ].take(limit).toList(),
    _changes.stream,
  );

  @override
  Stream<ReactionType?> watchMyReaction(String capsuleId, String uid) =>
      seeded(() => reactions[capsuleId]?[uid], _changes.stream);

  @override
  Future<void> setReaction(
    String capsuleId,
    String uid,
    ReactionType? type,
  ) async {
    _check();
    final map = reactions.putIfAbsent(capsuleId, () => {});
    type == null ? map.remove(uid) : map[uid] = type;
    changed();
  }

  @override
  Stream<List<CapsuleComment>> watchComments(
    String capsuleId, {
    int limit = 200,
  }) => seeded(() {
    final all = comments[capsuleId] ?? const <CapsuleComment>[];
    return all.length <= limit ? [...all] : all.sublist(all.length - limit);
  }, _changes.stream);

  @override
  Future<void> addComment(
    String capsuleId, {
    required String authorId,
    required String text,
    String? replyTo,
    String? replyToAuthorId,
  }) async {
    _check();
    comments
        .putIfAbsent(capsuleId, () => [])
        .add(
          CapsuleComment(
            id: 'c${++_ids}',
            capsuleId: capsuleId,
            authorId: authorId,
            text: text,
            createdAt: DateTime(2026, 1, 1).add(Duration(minutes: _ids)),
            replyTo: replyTo,
            replyToAuthorId: replyToAuthorId,
          ),
        );
    changed();
  }

  @override
  Future<void> deleteComment(String capsuleId, String commentId) async {
    _check();
    comments[capsuleId]?.removeWhere((c) => c.id == commentId);
    changed();
  }

  @override
  Future<void> report({
    required String reporterId,
    required ReportTarget target,
    required String targetPath,
    required ReportReason reason,
    String? details,
  }) async {
    _check();
    reports.add({
      'reporterId': reporterId,
      'target': target,
      'targetPath': targetPath,
      'reason': reason,
      'details': details,
    });
  }

  @override
  Stream<List<UnlockedAchievement>> watchAchievements(String uid) =>
      seeded(() => [...?achievements[uid]], _changes.stream);

  @override
  Stream<List<Announcement>> watchAnnouncements({int limit = 20}) =>
      seeded(() => announcements.take(limit).toList(), _changes.stream);

  final Map<String, WorldSummary> worlds = {};

  /// A stream of a test's own for a user (a summary that arrives late).
  final Map<String, Stream<WorldSummary>> worldStreams = {};

  @override
  Stream<WorldSummary> watchWorld(String uid) =>
      worldStreams[uid] ??
      seeded(() => worlds[uid] ?? WorldSummary.empty, _changes.stream);

  /// "uid/capsuleId" of every marker written.
  final List<String> viewed = [];

  @override
  Future<void> markViewed(String uid, String capsuleId) async =>
      viewed.add('$uid/$capsuleId');
}

class FakeImageStorageRepository implements ImageStorageRepository {
  final Map<String, String> urls = {};
  final List<String> calls = [];

  @override
  Future<String?> imageUrl(
    String uid,
    ProfileImageKind kind, {
    bool small = false,
  }) async => urls['$uid/${kind.name}'];

  @override
  Future<void> uploadProfileImage(String uid, Uint8List bytes) async {
    calls.add('upload-profile:$uid');
    urls['$uid/profile'] = 'https://img/$uid/profile';
  }

  @override
  Future<void> uploadBackgroundImage(String uid, Uint8List bytes) async {
    calls.add('upload-background:$uid');
    urls['$uid/background'] = 'https://img/$uid/background';
  }

  @override
  Future<void> deleteImage(String uid, ProfileImageKind kind) async {
    calls.add('delete-${kind.name}:$uid');
    urls.remove('$uid/${kind.name}');
  }
}

/// A stream that emits the current value on listen, then once per change.
/// Subscribes synchronously, so no change can be missed between the two.
Stream<T> seeded<T>(T Function() current, Stream<Object?> changes) =>
    Stream<T>.multi((controller) {
      controller.add(current());
      final sub = changes.listen((_) => controller.add(current()));
      controller.onCancel = sub.cancel;
    });
