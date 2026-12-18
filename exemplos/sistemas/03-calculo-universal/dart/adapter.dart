import 'contract.dart';

final class _Ports implements Port {
  @override
  String now() => 'fixed';

  @override
  String newId() => 'fixed';

  @override
  void emit(String event) {}
}

final ports = _Ports();
