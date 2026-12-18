import 'dart:io';

import 'add_discount.test.dart' as discount;
import 'cancel_invoice.test.dart' as cancel;
import 'issue_invoice.test.dart' as issue;

void main() {
  final cases = <(String, void Function())>[
    ('issue_invoice', issue.test),
    ('add_discount', discount.test),
    ('cancel_invoice', cancel.test),
  ];
  var failed = 0;
  for (final (name, fn) in cases) {
    try {
      fn();
      stdout.write('ok $name\n');
    } catch (error) {
      failed++;
      stdout.write('not ok $name: $error\n');
    }
  }
  stdout.write('test result: ${cases.length - failed} passed; $failed failed\n');
  if (failed > 0) exitCode = 1;
}
