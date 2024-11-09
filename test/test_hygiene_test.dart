import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards against a mistake that broke tests twice: scrolling without naming
/// the page's scroll area fails as soon as a page holds a text box (which
/// scrolls too). Every scrollUntilVisible call must pass `scrollable:`.
void main() {
  test('every scrollUntilVisible call names its scroll area', () {
    final offenders = <String>[];
    for (final file in Directory('test').listSync().whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      final source = file.readAsStringSync();
      final calls = RegExp(r'scrollUntilVisible\(([^;]*?)\);', dotAll: true);
      for (final m in calls.allMatches(source)) {
        if (!m.group(1)!.contains('scrollable:')) {
          final line = source.substring(0, m.start).split('\n').length;
          offenders.add('${file.path}:$line');
        }
      }
    }
    expect(offenders, isEmpty, reason: 'add scrollable: pageScroll');
  });
}
