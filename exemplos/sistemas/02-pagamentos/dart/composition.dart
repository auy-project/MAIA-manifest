import 'adapter.dart';
import 'contract.dart';
import 'record_received.dart';

final class Runtime {
  Runtime() {
    ports = Ports(
      listener: DeclaredListener(),
      receipts: receipts,
      clock: FixedClock(),
      ids: FixedIds(),
      hasher: Sha256(),
    );
    bus.subscribe((invoice) {
      recordReceived(eventSchema, eventName, operationId, invoice, ports);
    });
  }

  final EventBus bus = EventBus();
  final MemoryReceipts receipts = MemoryReceipts();
  late final Ports ports;

  Decision dispatch(String schema, String event, String operation, InvoiceIssued invoice) =>
      recordReceived(schema, event, operation, invoice, ports);

  AppError unmatched() => unmatched();
}

bool isFailure(Decision value) => isError(value);
