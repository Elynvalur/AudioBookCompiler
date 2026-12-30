import 'package:audio_book_compiler/models/cover.dart';
import 'package:flutter/widgets.dart';

class CoverThumbnail extends StatelessWidget {
  const CoverThumbnail({super.key, required this.cover, required this.width, required this.height});

  final Cover cover;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Image.memory(
      cover.bytes,
      cacheWidth: (width * dpr).toInt(),
      cacheHeight: (height * dpr).toInt(),
    );
  }
}
