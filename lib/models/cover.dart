import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'dart:typed_data';
import 'chapter.dart';

class Cover {
  Cover._(this.bytes, this.path, this.size);

  final Uint8List bytes;
  final String? path;
  final Size? size;

  Image thumbnail(BuildContext context, double width, double height) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Image.memory(
      bytes,
      cacheWidth: (width * dpr).toInt(),
      cacheHeight: (height * dpr).toInt(),
    );
  }

  static Future<Cover> fromPath(String path) async {
    final bytes = await File(path).readAsBytes();
    final image = await decodeImageFromList(bytes);

    final size = Size(image.width.toDouble(), image.height.toDouble());

    return Cover._(bytes, path, size);
  }

  static Future<Cover> fromMetaData(Chapter chapter) async {
    final processResult = await Process.run('ffmpeg', [
      '-i',
      chapter.file.path,
      '-map',
      '0:2',
      '-c',
      'copy',
      '-f',
      'mjpeg',
      '-loglevel',
      'quiet',
      'pipe:1',
    ], stdoutEncoding: null);

    final bytes = Uint8List.fromList(processResult.stdout);

    final image = await decodeImageFromList(bytes);
    final size = Size(image.width.toDouble(), image.height.toDouble());

    return Cover._(bytes, null, size);
  }
}
