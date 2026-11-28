// ignore: unused_import
import '../ffprobe.dart';

class Chapter {
  Chapter(this.filePath);

  final String filePath;
  late final String? initialTitle;
  String? title;
  int? tracknumber;
  Duration? duration;

  Map<String, dynamic>? tags;

  factory Chapter.fromFfprobe(String path, Map<String, dynamic> json) {
    //TODO
    throw UnimplementedError('fromFfprobe');
  }
}