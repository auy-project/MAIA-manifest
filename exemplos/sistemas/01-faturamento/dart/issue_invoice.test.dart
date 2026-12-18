import 'dart:io';

import 'adapter.dart';
import 'composition.dart';
import 'contract.dart';
import 'issue_invoice.dart';
import 'projection.dart';
import 'test_support.dart';

void test() {
  final adapter = Adapter();
  final result = issueInvoice(adapter);
  expect(result is Ok<(Invoice, Event)>, 'issue retorna sucesso');
  final (invoice, event) = (result as Ok<(Invoice, Event)>).value;
  expectEq(invoice.id, 'INV-0001', 'id fixo');
  expectEq(invoice.subtotalMinor, 25000, 'subtotal');
  expectEq(invoice.totalMinor, 25000, 'total');
  expectEq(event.name, 'InvoiceIssued', 'evento emitido');
  expectEq(event.schema, 'event/1', 'schema do evento');
  expectEq(event.listeners.join(','), 'payments.record_received', 'listener');
  expectEq(event.order, 1, 'ordem do evento');
  expectEq(adapter.clock, '2026-01-01T00:00:00Z', 'relógio injetado');
  final s = semantic(invoice);
  expectEq(s.value, 'R\$ 250,00', 'valor semântico');
  expectEq(s.alternative, 'duas linhas; total 250 reais', 'alternativa');
  final outcome = run('issue_invoice');
  expect(outcome is SnapshotOutcome, 'issue produz snapshot');
  if (outcome is SnapshotOutcome) {
    expectEq(outcome.snapshot, File('golden/issue_invoice.json').readAsStringSync(), 'golden de issue');
  }
}
