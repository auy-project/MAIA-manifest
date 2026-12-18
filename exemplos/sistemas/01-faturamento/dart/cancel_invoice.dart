import 'adapter.dart';
import 'contract.dart';

Result<(Invoice, Event)> cancelInvoice(Adapter adapter, Invoice invoice) {
  if (invoice.status == Status.cancelled) {
    return const Err(StructuredError(
      code: 'invoice.conflict',
      message: 'Nota já cancelada.',
      reproduce: 'repo run cancel_invoice --json',
      hint: 'Cancele uma nota emitida ou com desconto',
      retryable: false,
    ));
  }
  final next = invoice.copyWith(status: Status.cancelled);
  const event = Event(
    name: 'InvoiceCancelled',
    schema: 'event/1',
    listeners: <String>[],
    order: 2,
  );
  adapter.publish(event);
  return Ok((next, event));
}
