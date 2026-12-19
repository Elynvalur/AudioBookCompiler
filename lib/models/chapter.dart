// ignore: unused_import
import 'dart:convert';

import 'package:flutter/cupertino.dart';

import '../ffprobe.dart';

class Chapter {
  Chapter._(this.filePath);

  final String filePath;
  late final String? initialTitle;
  late Map<String, dynamic> tags;
  String? title;
  String? album;
  String? artist;
  String? genre;
  int? tracknumber;
  Duration? duration;

  static Future<Chapter> fromFfprobe(String path) async {
    Chapter chapter = Chapter._(path);
    Map<String, dynamic> tags = await readMetadata(chapter);
    chapter.tags = tags;

    try {
      final d = double.parse(chapter.tags!['format']['duration']);
      final duration = Duration(microseconds: (d * 1000000).round());
      final title = (chapter.tags['format']['tags']['title'] as String);
      final album = (chapter.tags['format']['tags']['album'] as String);
      final artist = (chapter.tags['format']['tags']['artist'] as String);
      final genre = (chapter.tags['format']['tags']['genre'] as String);
      final tracknumber = int.parse(
        (chapter.tags['format']['tags']['track'] as String).split('/').first,
      );

      chapter.duration = duration;
      chapter.tracknumber = tracknumber;
      chapter.title = title;
      chapter.initialTitle = title;
      chapter.album = album;
      chapter.artist = artist;
      chapter.genre = genre;
    } catch (e) {
      debugPrint(e.toString());
    }

    return chapter;
  }
}
