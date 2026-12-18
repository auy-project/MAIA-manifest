final class Line {
  const Line(this.sku, this.qty, this.unitMinor);
  final String sku;
  final int qty;
  final int unitMinor;
}

enum Status { issued, discounted, cancelled }

final class Invoice {
  const Invoice({
    required this.id,
    required this.lines,
    required this.subtotalMinor,
    required this.discountPercent,
    required this.totalMinor,
    required this.status,
  });

  final String id;
  final List<Line> lines;
  final int subtotalMinor;
  final int discountPercent;
  final int totalMinor;
  final Status status;

  Invoice copyWith({int? discountPercent, int? totalMinor, Status? status}) => Invoice(
        id: id,
        lines: lines,
        subtotalMinor: subtotalMinor,
        discountPercent: discountPercent ?? this.discountPercent,
        totalMinor: totalMinor ?? this.totalMinor,
        status: status ?? this.status,
      );
}

final class Event {
  const Event({
    required this.name,
    required this.schema,
    required this.listeners,
    required this.order,
  });

  final String name;
  final String schema;
  final List<String> listeners;
  final int order;
}

final class StructuredError {
  const StructuredError({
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

sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.error);
  final StructuredError error;
}

const operations = <String>['issue_invoice', 'add_discount', 'cancel_invoice'];
const fixedId = 'INV-0001';
const fixedClock = '2026-01-01T00:00:00Z';
