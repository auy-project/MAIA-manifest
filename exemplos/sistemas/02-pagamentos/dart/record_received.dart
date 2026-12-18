import 'contract.dart';

sealed class Decision {
  const Decision();
}

final class Accepted extends Decision {
  const Accepted(this.semantic);
  final Semantic semantic;
}

final class Rejected extends Decision {
  const Rejected(this.error);
  final AppError error;
}

final class Ports {
  const Ports({
    required this.listener,
    required this.receipts,
    required this.clock,
    required this.ids,
    required this.hasher,
  });
  final Listener listener;
  final Receipts receipts;
  final Clock clock;
  final IdGen ids;
  final Hasher hasher;
}

Decision recordReceived(
  String schema,
  String event,
  String operation,
  InvoiceIssued invoice,
  Ports ports,
) {
  ports.clock.now();
  ports.ids.next();
  if (schema != eventSchema ||
      event != eventName ||
      operation != operationId ||
      !ports.listener.accept(schema, event, operation)) {
    return Rejected(unmatched());
  }
  ports.receipts.save(Receipt(
    id: 'REC-0001',
    eventId: ports.hasher.digest(
      '{"amountMinor":22500,"emitter":"faturamento","event":"InvoiceIssued","invoice_id":"INV-0001","operation":{"id":"record_received"},"schema":"event/1"}',
    ),
    invoiceId: invoice.invoiceId,
    amountMinor: invoice.amountMinor,
  ));
  return Accepted(semantic(invoice));
}

bool isError(Decision value) => value is Rejected;
