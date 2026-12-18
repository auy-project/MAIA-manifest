import 'dart:io';

import 'commit.test.dart' as tests;

void main() {
  var failed = 0;
  try {
    tests.test();
    stdout.write('ok 03-calculo-universal\n');
  } catch (error) {
    failed++;
    stdout.write('not ok 03-calculo-universal: $error\n');
  }
  stdout.write('test result: ${1 - failed} passed; $failed failed\n');
  if (failed > 0) exitCode = 1;
}
