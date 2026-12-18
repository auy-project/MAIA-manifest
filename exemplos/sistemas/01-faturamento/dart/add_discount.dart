import 'contract.dart';

Result<(Invoice, Event)> addDiscount(Invoice invoice, int percent) {
  if (percent < 0 || percent > 100) {
    return const Err(StructuredError(
      code: 'invalid.discount',
      message: 'Desconto fora do intervalo.',
      reproduce: 'repo run add_discount --json',
      hint: 'Informe um percentual entre 0 e 100',
      retryable: false,
    ));
  }
  final next = invoice.copyWith(
    discountPercent: percent,
    totalMinor: (invoice.subtotalMinor * (100 - percent)) ~/ 100,
    status: Status.discounted,
  );
  return Ok((next, const Event(name: '', schema: '', listeners: <String>[], order: 0)));
}
