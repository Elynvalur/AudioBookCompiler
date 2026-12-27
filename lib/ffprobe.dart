import 'dart:io';
import 'dart:convert';
import 'models/chapter.dart';

// shortcut: uses Homebrew's ffmpeg/ffprobe; bundle ffmpeg before distributing the app
String _tool(String name) => [
  '/opt/homebrew/bin/$name',
  '/usr/local/bin/$name',
].firstWhere((p) => File(p).existsSync(), orElse: () => name);

Future<Map<String, dynamic>> readMetadata(Chapter chapter) async {
//     {
//     "format": {
//         "duration": "1329.945011",
//         "tags": {
//             "major_brand": "M4A ",
//             "minor_version": "1",
//             "compatible_brands": "M4A mp41mp42",
//             "creation_time": "2026-02-07T18:57:48.000000Z",
//             "title": "Chapter 2: The Vanishing Glass",
//             "track": "3/19",
//             "album": "Harry Potter and the Philosopher's Stone",
//             "genre": "Audiobooks",
//             "artist": "J. K. Rowling",
//             "encoder": "Audiobook Builder 2.2.9 (www.splasm.com), macOS 13.7.8",
//             "media_type": "2"
//         }
//     }
// }

try {
  final r = await Process.run(_tool('ffprobe'), [
    '-v',
    'error',
    '-show_entries',
    'format=duration:format_tags',
    '-of',
    'json',
    chapter.file.path,
  ]);

  Map<String, dynamic> metaTags =
      jsonDecode(r.stdout as String) as Map<String, dynamic>;

  return metaTags;
} on Exception catch (e) {
  stderr.write(e.toString());
  return {};
}
}