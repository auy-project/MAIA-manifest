const eventSchema = 'event/1';
const eventName = 'InvoiceIssued';
const operationId = 'record_received';
const errorCode = 'unmatched.error';

final class InvoiceIssued {
  const InvoiceIssued({required this.invoiceId, required this.amountMinor});
  final String invoiceId;
  final int amountMinor;
}

final class Semantic {
  const Semantic({
    required this.id,
    required this.name,
    required this.nature,
    required this.value,
    required this.lang,
    required this.status,
    required this.alternative,
  });
  final String id;
  final String name;
  final String nature;
  final String value;
  final String lang;
  final String status;
  final String alternative;
}

final class Receipt {
  const Receipt({
    required this.id,
    required this.eventId,
    required this.invoiceId,
    required this.amountMinor,
  });
  final String id;
  final String eventId;
  final String invoiceId;
  final int amountMinor;
}

abstract interface class Receipts {
  bool save(Receipt receipt);
  int count();
  Receipt? first();
}

abstract interface class Clock {
  String now();
}

abstract interface class IdGen {
  String next();
}

abstract interface class Listener {
  bool accept(String schema, String event, String operation);
}

abstract interface class Hasher {
  String digest(String canonical);
}

final class AppError {
  const AppError({
    required this.code,
    required this.message,
    required this.reproduce,
    required this.hint,
    required this.retryable,
  });
  final String code;
  final String message;
  final String reproduce;
  final String hint;
  final bool retryable;
}

AppError unmatched() => const AppError(
      code: errorCode,
      message: 'Evento sem correspondência.',
      reproduce: 'pagamentos run record_received --json',
      hint: 'Opções: schema event/1, evento InvoiceIssued, listener record_received',
      retryable: false,
    );

String eventId(String canonical, Hasher hasher) => hasher.digest(canonical);

Semantic semantic(InvoiceIssued invoice) {
  final reais = invoice.amountMinor ~/ 100;
  final cents = invoice.amountMinor % 100;
  return Semantic(
    id: 'payments.receipt',
    name: 'Recebimento REC-0001',
    nature: 'money',
    value: 'R\$ $reais,${cents.toString().padLeft(2, '0')}',
    lang: 'pt-BR',
    status: 'saved',
    alternative: 'recebimento da nota ${invoice.invoiceId}, sem dados de pagador',
  );
}
