import 'dart:convert';
import 'dart:io';

import 'adapter.dart';
import 'composition.dart';
import 'contract.dart';
import 'record_received.dart';

Map<String, Object?> semanticMap(Semantic value) => <String, Object?>{
      'id': value.id,
      'name': value.name,
      'nature': value.nature,
      'value': value.value,
      'lang': value.lang,
      'status': value.status,
      'alternative': value.alternative,
    };

Map<String, Object?> errorMap(AppError value) => <String, Object?>{
      'code': value.code,
      'message': value.message,
      'reproduce': value.reproduce,
      'hint': value.hint,
      'retryable': value.retryable,
    };

Map<String, Object?> receiptMap(Receipt value) => <String, Object?>{
      'id': value.id,
      'event_id': value.eventId,
      'invoice_id': value.invoiceId,
      'amountMinor': value.amountMinor,
    };

String envelope(String command, Map<String, Object?> data, Map<String, Object?>? error, bool success) =>
    jsonEncode(<String, Object?>{
      'success': success,
      'command': command,
      'data': data,
      'error': error,
      'warnings': <Object?>[],
    });

void main(List<String> args) {
  const invoice = InvoiceIssued(invoiceId: 'INV-0001', amountMinor: 22500);
  final runtime = Runtime();
  final command = args.isNotEmpty ? args[0] : '';
  switch (command) {
    case 'run':
      if (args.length > 1 && args[1] == 'replay') {
        for (var i = 0; i < 3; i++) {
          runtime.dispatch(eventSchema, eventName, operationId, invoice);
        }
        final value = runtime.dispatch(eventSchema, eventName, operationId, invoice);
        if (isFailure(value)) exit(8);
        final accepted = value as Accepted;
        stdout.writeln(envelope(
          'run',
          <String, Object?>{
            'semantic': semanticMap(accepted.semantic),
            'receipt_count': runtime.receipts.count(),
          },
          null,
          true,
        ));
        return;
      }
      if (args.length > 1 && args[1] == 'unmatched') {
        final value = runtime.dispatch('event/unknown', eventName, operationId, invoice);
        final error = isFailure(value) ? (value as Rejected).error : runtime.unmatched();
        stdout.writeln(envelope('run', <String, Object?>{}, errorMap(error), false));
        return;
      }
      final value = runtime.dispatch(eventSchema, eventName, operationId, invoice);
      if (isFailure(value)) exit(8);
      stdout.writeln(envelope(
        'run',
        <String, Object?>{'semantic': semanticMap((value as Accepted).semantic)},
        null,
        true,
      ));
      return;
    case 'golden':
      stdout.writeln(envelope(
        'golden',
        <String, Object?>{
          'receipt': receiptMap(Receipt(
            id: 'REC-0001',
            eventId: eventId(
              '{"amountMinor":22500,"emitter":"faturamento","event":"InvoiceIssued","invoice_id":"INV-0001","operation":{"id":"record_received"},"schema":"event/1"}',
              Sha256(),
            ),
            invoiceId: 'INV-0001',
            amountMinor: 22500,
          )),
          'actor_hash': '94bcaaa4',
          'schema_projection': eventSchema,
          'event_projection': eventName,
        },
        null,
        true,
      ));
      return;
    default:
      stderr.writeln('pagamentos: unsupported command: $command');
      exit(2);
  }
}
