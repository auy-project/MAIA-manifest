import 'dart:io';

import 'record_received.test.dart' as tests;

void main() {
  var failed = 0;
  for (final (name, fn) in tests.cases) {
    try {
      fn();
      stdout.write('ok $name\n');
    } catch (error) {
      failed++;
      stdout.write('not ok $name: $error\n');
    }
  }
  stdout.write('test result: ${tests.cases.length - failed} passed; $failed failed\n');
  if (failed > 0) exitCode = 1;
}
