import 'contract.dart';
import 'json.dart' as j;

StructuredError unmatched(String operation) => const StructuredError(
      code: 'unmatched.operation',
      message: 'Operação desconhecida.',
      reproduce: 'repo run <verb> --json',
      hint: 'Operações válidas: issue_invoice, add_discount, cancel_invoice',
      retryable: false,
    );

Semantic semantic(Invoice invoice) {
  final reais = invoice.totalMinor ~/ 100;
  final cents = invoice.totalMinor % 100;
  final discount = invoice.discountPercent > 0 ? ', desconto de ${invoice.discountPercent} por cento' : '';
  return Semantic(
    id: 'billing.invoice',
    name: 'Nota fiscal ${invoice.id}',
    nature: 'money',
    value: 'R\$ $reais,${cents.toString().padLeft(2, '0')}',
    lang: 'pt-BR',
    status: 'saved',
    alternative: 'duas linhas$discount; total $reais reais',
  );
}

String projection(Invoice invoice) {
  final s = semantic(invoice);
  final count = switch (invoice.status) {
    Status.issued => 1,
    Status.discounted => 2,
    Status.cancelled => 3,
  };
  final trace = operations.take(count).map(j.stringify).toList();
  final skus = invoice.lines.map((line) => j.stringify(line.sku)).toList();
  return j.pretty(j.object(<(String, String)>[
    ('semantic', j.object(<(String, String)>[
      ('id', j.stringify(s.id)),
      ('name', j.stringify(s.name)),
      ('nature', j.stringify(s.nature)),
      ('value', j.stringify(s.value)),
      ('lang', j.stringify(s.lang)),
      ('status', j.stringify(s.status)),
      ('alternative', j.stringify(s.alternative)),
    ], 4)),
    ('json', j.object(<(String, String)>[
      ('id', j.stringify(s.id)),
      ('sku', j.array(skus, 4)),
      ('totalMinor', '${invoice.totalMinor}'),
      ('status', j.stringify(s.status)),
    ], 4)),
    ('summary', j.stringify('${s.name} — ${s.value} — salva.')),
    ('trace', j.array(trace, 4)),
  ], 2));
}

String snapshot(Invoice invoice, Event event, String operation) {
  final lines = invoice.lines
      .map((line) => j.object(<(String, String)>[
            ('sku', j.stringify(line.sku)),
            ('qty', '${line.qty}'),
            ('unitMinor', '${line.unitMinor}'),
          ], 6))
      .toList();
  final listeners = event.listeners.map(j.stringify).toList();
  return j.pretty(j.object(<(String, String)>[
    ('operation', j.stringify(operation)),
    ('invoice', j.object(<(String, String)>[
      ('id', j.stringify(invoice.id)),
      ('lines', j.array(lines, 4)),
      ('subtotalMinor', '${invoice.subtotalMinor}'),
      ('discountPercent', '${invoice.discountPercent}'),
      ('totalMinor', '${invoice.totalMinor}'),
      ('status', j.stringify(invoice.status.name)),
    ], 2)),
    ('event', j.object(<(String, String)>[
      ('name', event.name.isEmpty ? 'null' : j.stringify(event.name)),
      ('schema', event.schema.isEmpty ? 'null' : j.stringify(event.schema)),
      ('listeners', j.array(listeners, 4)),
      ('order', '${event.order}'),
    ], 2)),
    ('projections', projection(invoice).trimRight()),
  ], 0));
}

String errorJson(StructuredError error) => j.pretty(j.object(<(String, String)>[
      ('code', j.stringify(error.code)),
      ('message', j.stringify(error.message)),
      ('reproduce', j.stringify(error.reproduce)),
      ('hint', j.stringify(error.hint)),
      ('retryable', error.retryable ? 'true' : 'false'),
    ], 0));
