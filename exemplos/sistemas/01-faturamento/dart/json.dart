String spaces(int count) => ''.padRight(count);

String stringify(String value) {
  final out = StringBuffer('"');
  for (final rune in value.runes) {
    switch (rune) {
      case 0x22:
        out.write(r'\"');
      case 0x5c:
        out.write(r'\\');
      case 0x0a:
        out.write(r'\n');
      default:
        if (rune <= 0x1f) {
          out.write('\\u${rune.toRadixString(16).padLeft(4, '0')}');
        } else {
          out.writeCharCode(rune);
        }
    }
  }
  out.write('"');
  return out.toString();
}

String array(List<String> items, int indent) {
  if (items.isEmpty) return '[]';
  final pad = spaces(indent + 4);
  final close = spaces(indent + 2);
  return '[\n${items.map((item) => '$pad$item').join(',\n')}\n$close]';
}

String object(List<(String, String)> fields, int indent) {
  if (fields.isEmpty) return '{}';
  final pad = spaces(indent + 2);
  final close = spaces(indent);
  final body = fields.map((field) => '$pad${stringify(field.$1)}: ${field.$2}').join(',\n');
  return '{\n$body\n$close}';
}

String pretty(String value) => '$value\n';
