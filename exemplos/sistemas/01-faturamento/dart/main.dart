import 'dart:convert';
import 'dart:io';

import 'add_discount.dart';
import 'adapter.dart';
import 'composition.dart';
import 'contract.dart';
import 'issue_invoice.dart';
import 'projection.dart';
import 'sha256.dart';

String demo() {
  final adapter = Adapter();
  final issued = issueInvoice(adapter);
  if (issued is Err<(Invoice, Event)>) return errorJson(issued.error);
  final next = addDiscount((issued as Ok<(Invoice, Event)>).value.$1, 10);
  if (next is Err<(Invoice, Event)>) return errorJson(next.error);
  final s = semantic((next as Ok<(Invoice, Event)>).value.$1);
  final node = <String, Object?>{
    'id': s.id,
    'name': s.name,
    'nature': s.nature,
    'value': s.value,
    'lang': s.lang,
    'status': s.status,
    'alternative': s.alternative,
  };
  return '${const JsonEncoder.withIndent('  ').convert(node)}\n';
}

String measure(int start, int tests, int assertions, int gates) {
  final golden = File('golden/issue_invoice.json').readAsBytesSync();
  final elapsed = DateTime.now().millisecondsSinceEpoch - start;
  final envelope = <String, Object?>{
    'language': 'dart',
    'system': '01-faturamento',
    'status': 'pass',
    'tests': tests,
    'assertions': assertions,
    'gates': gates,
    'golden_sha256': sha256Hex(golden),
    'elapsed_ms': elapsed,
    'runner': 'native',
  };
  return '${const JsonEncoder.withIndent('  ').convert(envelope)}\n';
}

void main(List<String> args) {
  final cmd = args.isNotEmpty ? args[0] : '';
  final String out;
  if (cmd == 'run') {
    out = render(run(args.length > 1 ? args[1] : ''));
  } else if (cmd == 'semantic') {
    out = demo();
  } else if (cmd == 'measure') {
    final start = args.length > 1 ? int.parse(args[1]) : DateTime.now().millisecondsSinceEpoch;
    final tests = args.length > 2 ? int.parse(args[2]) : 0;
    final assertions = args.length > 3 ? int.parse(args[3]) : 0;
    final gates = args.length > 4 ? int.parse(args[4]) : 0;
    out = measure(start, tests, assertions, gates);
  } else {
    out = 'faturamento: run <verb> | semantic | verify | measure\n';
  }
  stdout.write(out);
}
