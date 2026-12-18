import 'adapter.dart';
import 'composition.dart';
import 'contract.dart';
import 'record_received.dart';
import 'test_support.dart';

const invoice = InvoiceIssued(invoiceId: 'INV-0001', amountMinor: 22500);

Ports ports() => Ports(
      listener: DeclaredListener(),
      receipts: MemoryReceipts(),
      clock: FixedClock(),
      ids: FixedIds(),
      hasher: Sha256(),
    );

void oneReceipt() {
  final p = ports();
  final value = recordReceived(eventSchema, eventName, operationId, invoice, p);
  expect(!isError(value), 'evento correspondente é aceito');
  if (!isError(value)) {
    final accepted = value as Accepted;
    expectEq(accepted.semantic.name, 'Recebimento REC-0001', 'nome semântico');
    expectEq(accepted.semantic.value, 'R\$ 225,00', 'valor semântico');
  }
  expectEq(p.receipts.count(), 1, 'um recibo');
}

void replay() {
  final p = ports();
  recordReceived(eventSchema, eventName, operationId, invoice, p);
  recordReceived(eventSchema, eventName, operationId, invoice, p);
  expectEq(p.receipts.count(), 1, 'replay não duplica');
}

void unknownSchema() {
  final p = ports();
  final value = recordReceived('event/unknown', eventName, operationId, invoice, p);
  expect(isError(value), 'schema desconhecido falha');
  if (isError(value)) expectEq((value as Rejected).error.code, 'unmatched.error', 'código do erro');
  expectEq(p.receipts.count(), 0, 'nada gravado');
}

void undeclaredListener() {
  final p = ports();
  final closed = _ClosedListener();
  final value = recordReceived(eventSchema, eventName, operationId, invoice, Ports(
    listener: closed,
    receipts: p.receipts,
    clock: p.clock,
    ids: p.ids,
    hasher: p.hasher,
  ));
  expect(isError(value), 'listener não declarado falha');
  expectEq(p.receipts.count(), 0, 'nada gravado');
}

void busProvenance() {
  final runtime = Runtime();
  runtime.bus.publish(invoice);
  expectEq(runtime.receipts.count(), 1, 'bus entrega um recibo');
  expectEq(
    runtime.receipts.first()?.eventId,
    '8df9d7e9e66d34443f97b1c8dc518885ed90b34e06f814b9b8abc9572fd16571',
    'event_id canônico',
  );
}

final class _ClosedListener implements Listener {
  @override
  bool accept(String schema, String event, String operation) => false;
}

final cases = <(String, void Function())>[
  ('one receipt from matching event', oneReceipt),
  ('replay does not create a second receipt', replay),
  ('unknown schema fails loud', unknownSchema),
  ('undeclared listener fails loud', undeclaredListener),
  ('bus delivers a matching event and fixes provenance', busProvenance),
];
