import 'models/cover.dart';
import 'package:flutter/widgets.dart';

class CoverThumbnail extends StatelessWidget {
  const CoverThumbnail({super.key, required this.cover, this.width, this.height})
    : assert(
        (width == null) != (height == null),
        'Expected either width or height, not both and not neither.',
      );

  final Cover cover;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    // Device pixel ratio: physical pixels per logical pixel (e.g. 2.0 on Retina).
    // cacheWidth/cacheHeight are physical pixels, so logical sizes get scaled by it.
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Image.memory(
      cover.bytes,
      cacheWidth: width == null ? null : (width! * dpr).toInt(),
      cacheHeight: height == null ? null : (height! * dpr).toInt(),
    );
  }
}
