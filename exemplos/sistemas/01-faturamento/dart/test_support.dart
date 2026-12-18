int _assertions = 0;

int get assertions => _assertions;

void resetAssertions() {
  _assertions = 0;
}

void expect(bool condition, String name) {
  _assertions++;
  if (!condition) throw StateError('falhou: $name');
}

void expectEq<T>(T actual, T expected, String name) {
  expect(actual == expected, '$name (esperado $expected, obtido $actual)');
}
