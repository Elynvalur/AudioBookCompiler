import 'package:flutter_test/flutter_test.dart';

void main(){
  test('capitalize macht den ersten Buchstaben groß', () {

    Iterable<String> filetypes = ['mp4', 'm4b'];

    final regexPattern = RegExp('^(${filetypes.map(RegExp.escape).join('|')})\$');

    expect('testfile.mp4'.split('.').last.contains(regexPattern), true);
    expect('testfile.2mp4'.split('.').last.contains(regexPattern), false);
  });
}

// ['.masd', '.sfsfsf'] => r'(\.masd|\.sfsfsf)$'