import 'add_discount.dart';
import 'adapter.dart';
import 'cancel_invoice.dart';
import 'contract.dart';
import 'issue_invoice.dart';
import 'projection.dart';

sealed class Outcome {
  const Outcome();
}

final class SnapshotOutcome extends Outcome {
  const SnapshotOutcome(this.snapshot);
  final String snapshot;
}

final class ErrorOutcome extends Outcome {
  const ErrorOutcome(this.error);
  final StructuredError error;
}

Outcome run(String operation) {
  final adapter = Adapter();
  final issued = issueInvoice(adapter);
  if (issued is Err<(Invoice, Event)>) return ErrorOutcome(issued.error);

  var current = (issued as Ok<(Invoice, Event)>).value;
  var event = current.$2;

  if (operation == 'add_discount') {
    final next = addDiscount(current.$1, 10);
    if (next is Err<(Invoice, Event)>) return ErrorOutcome(next.error);
    current = (next as Ok<(Invoice, Event)>).value;
    event = current.$2;
  } else if (operation == 'cancel_invoice') {
    final discounted = addDiscount(current.$1, 10);
    if (discounted is Err<(Invoice, Event)>) return ErrorOutcome(discounted.error);
    final next = cancelInvoice(adapter, (discounted as Ok<(Invoice, Event)>).value.$1);
    if (next is Err<(Invoice, Event)>) return ErrorOutcome(next.error);
    current = (next as Ok<(Invoice, Event)>).value;
    event = current.$2;
  } else if (operation != 'issue_invoice') {
    return ErrorOutcome(unmatched(operation));
  }

  return SnapshotOutcome(snapshot(current.$1, event, operation));
}

String render(Outcome outcome) => switch (outcome) {
      SnapshotOutcome(:final snapshot) => snapshot,
      ErrorOutcome(:final error) => errorJson(error),
    };
