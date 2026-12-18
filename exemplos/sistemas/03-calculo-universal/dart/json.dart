import 'dart:convert';

Object? toJsonValue(Object? value) {
  if (value is BigInt) {
    final asInt = value.toInt();
    return asInt.toString() == value.toString() ? asInt : value.toString();
  }
  if (value is Map) {
    return <String, Object?>{
      for (final entry in value.entries) entry.key.toString(): toJsonValue(entry.value),
    };
  }
  if (value is List) return value.map(toJsonValue).toList();
  return value;
}

String stringify(Object? value, {bool pretty = false}) {
  final normalizedValue = toJsonValue(value);
  final text = pretty
      ? const JsonEncoder.withIndent('  ').convert(normalizedValue)
      : jsonEncode(normalizedValue);
  return '$text\n';
}

String normalized(Object? value) => jsonEncode(jsonDecode(stringify(value)));

Object? sortKeys(Object? value) {
  if (value is List) return value.map(sortKeys).toList();
  if (value is Map) {
    final keys = value.keys.map((key) => key.toString()).toList()..sort();
    return <String, Object?>{for (final key in keys) key: sortKeys(value[key])};
  }
  return value;
}

String goldenNormalized(String text) => jsonEncode(sortKeys(jsonDecode(text)));
