import 'dart:io';

import 'add_discount.dart';
import 'adapter.dart';
import 'cancel_invoice.dart';
import 'composition.dart';
import 'contract.dart';
import 'issue_invoice.dart';
import 'projection.dart';
import 'test_support.dart';

void test() {
  final adapter = Adapter();
  final issued = issueInvoice(adapter) as Ok<(Invoice, Event)>;
  final discounted = addDiscount(issued.value.$1, 10) as Ok<(Invoice, Event)>;
  final result = cancelInvoice(adapter, discounted.value.$1);
  expect(result is Ok<(Invoice, Event)>, 'cancelamento aceito');
  final (invoice, event) = (result as Ok<(Invoice, Event)>).value;
  expectEq(invoice.status, Status.cancelled, 'status cancelado');
  expectEq(invoice.totalMinor, 22500, 'total preservado');
  expectEq(event.name, 'InvoiceCancelled', 'evento de cancelamento');
  expectEq(event.schema, 'event/1', 'schema do cancelamento');
  expectEq(event.order, 2, 'ordem do cancelamento');
  expectEq(semantic(invoice).status, 'saved', 'status semântico');
  expect(cancelInvoice(adapter, invoice) is Err<(Invoice, Event)>, 'segundo cancelamento recusado');
  final outcome = run('cancel_invoice');
  expect(outcome is SnapshotOutcome, 'cancelamento produz snapshot');
  if (outcome is SnapshotOutcome) {
    expectEq(outcome.snapshot, File('golden/cancel_invoice.json').readAsStringSync(), 'golden de cancelamento');
  }
}
