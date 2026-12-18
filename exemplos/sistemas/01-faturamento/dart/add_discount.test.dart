import 'dart:io';

import 'add_discount.dart';
import 'adapter.dart';
import 'composition.dart';
import 'contract.dart';
import 'issue_invoice.dart';
import 'projection.dart';
import 'test_support.dart';

void test() {
  final adapter = Adapter();
  final issued = issueInvoice(adapter) as Ok<(Invoice, Event)>;
  final result = addDiscount(issued.value.$1, 10);
  expect(result is Ok<(Invoice, Event)>, 'desconto aceito');
  final (invoice, event) = (result as Ok<(Invoice, Event)>).value;
  expectEq(invoice.totalMinor, 22500, 'total com desconto');
  expectEq(invoice.discountPercent, 10, 'percentual');
  expectEq(invoice.status, Status.discounted, 'status descontado');
  expectEq(event.order, 0, 'desconto não emite evento');
  expectEq(semantic(invoice).value, 'R\$ 225,00', 'valor semântico');
  expect(addDiscount(issued.value.$1, 101) is Err<(Invoice, Event)>, 'desconto inválido recusado');
  final outcome = run('add_discount');
  expect(outcome is SnapshotOutcome, 'desconto produz snapshot');
  if (outcome is SnapshotOutcome) {
    expectEq(outcome.snapshot, File('golden/add_discount.json').readAsStringSync(), 'golden de desconto');
  }
}
