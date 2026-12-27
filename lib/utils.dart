import 'package:file_selector/file_selector.dart';

enum ChapterListSort { byTrackNumber, byTitleName }

bool hasExtension(String path, XTypeGroup types) =>
    types.extensions!.contains(path.split('.').last.toLowerCase());

final XTypeGroup coverFileTypes = XTypeGroup(
  label: 'images',
  extensions: <String>['png', 'jpg', 'jpeg'],
);

final XTypeGroup audioBookFileTypes = XTypeGroup(
  label: 'audio files',
  extensions: <String>['m4a', 'm4b', 'mp3'],
);
