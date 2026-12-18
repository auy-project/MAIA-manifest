import 'adapter.dart';
import 'contract.dart';

Result<(Invoice, Event)> issueInvoice(Adapter adapter) {
  const lines = <Line>[Line('A', 2, 10000), Line('B', 1, 5000)];
  final subtotalMinor = lines.fold<int>(0, (sum, line) => sum + line.qty * line.unitMinor);
  final invoice = Invoice(
    id: adapter.newId(),
    lines: lines,
    subtotalMinor: subtotalMinor,
    discountPercent: 0,
    totalMinor: subtotalMinor,
    status: Status.issued,
  );
  const event = Event(
    name: 'InvoiceIssued',
    schema: 'event/1',
    listeners: <String>['payments.record_received'],
    order: 1,
  );
  adapter.publish(event);
  return Ok((invoice, event));
}
