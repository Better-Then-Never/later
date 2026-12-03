import 'package:flutter/material.dart';

import '../../data/services/app_image_cache.dart';
import '../loading/later_loading.dart';

/// A photo from the network with the app's placeholders (Figma "Loading
/// states", rule 6): its place in surface-muted with a faint camera and the
/// shimmer while it loads, the photo fading in over 150 ms; "Tap to retry"
/// when it cannot be loaded.
///
/// Photos come from the disk cache after the first download and are decoded
/// at a bucketed width (AppImageCache), from [cacheWidth] when given, else
/// from the space the widget gets.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.cacheWidth,
    this.placeholder,
  });

  final String url;
  final BoxFit fit;

  /// Decode width in pixels (rounded up to a bucket).
  final int? cacheWidth;

  /// Shown while the photo loads instead of the grey card (the photo fades
  /// in over it).
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    final cacheWidth = this.cacheWidth;
    if (cacheWidth != null) {
      return _image(AppImageCache.decodeWidth(cacheWidth * 1.0, 1));
    }
    return LayoutBuilder(
      builder: (context, constraints) => _image(
        constraints.hasBoundedWidth
            ? AppImageCache.decodeWidth(
                constraints.maxWidth,
                MediaQuery.devicePixelRatioOf(context),
              )
            : null,
      ),
    );
  }

  Widget _image(int? width) => LaterPhoto(
    image: AppImageCache.provider(url, width: width),
    fit: fit,
    placeholder: placeholder,
  );
}
