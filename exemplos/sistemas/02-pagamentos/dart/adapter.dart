import 'dart:convert';

import 'contract.dart';
import 'sha256.dart';

final class MemoryReceipts implements Receipts {
  final List<Receipt> _rows = <Receipt>[];

  @override
  bool save(Receipt receipt) {
    if (_rows.any((row) => row.eventId == receipt.eventId)) return false;
    _rows.add(receipt);
    return true;
  }

  @override
  int count() => _rows.length;

  @override
  Receipt? first() => _rows.isEmpty ? null : _rows.first;
}

final class DeclaredListener implements Listener {
  @override
  bool accept(String schema, String event, String operation) =>
      schema == eventSchema && event == eventName && operation == operationId;
}

final class FixedClock implements Clock {
  @override
  String now() => '2026-01-02T03:04:05Z';
}

final class FixedIds implements IdGen {
  @override
  String next() => 'REC-0001';
}

typedef Handler = void Function(InvoiceIssued);

final class EventBus {
  final List<Handler> _handlers = <Handler>[];

  void subscribe(Handler handler) => _handlers.add(handler);

  void publish(InvoiceIssued invoice) {
    for (final handler in _handlers) {
      handler(invoice);
    }
  }
}

final class Sha256 implements Hasher {
  @override
  String digest(String canonical) => sha256Hex(utf8.encode(canonical));
}
