const system = 'calculo-universal';
const operations = <String>['commit', 'hydrate'];
const roundStrategies = <String>['NBR5891'];

final class Rational {
  const Rational(this.n, this.d);
  final BigInt n;
  final BigInt d;
}

final class Policy {
  const Policy({
    required this.sealPolicyId,
    required this.encoder,
    required this.roundStrategy,
    required this.contextLabel,
    required this.actorHash,
  });
  final String sealPolicyId;
  final String encoder;
  final String roundStrategy;
  final String contextLabel;
  final String actorHash;
}

final class Expression {
  const Expression({required this.principal, required this.rate, required this.time});
  final BigInt principal;
  final Rational rate;
  final int time;
}

final class Rounding {
  const Rounding({required this.strategy, required this.places});
  final String strategy;
  final int places;
}

final class Ast {
  const Ast({
    required this.version,
    required this.expression,
    required this.policy,
    required this.rounding,
  });
  final String version;
  final Expression expression;
  final Policy policy;
  final Rounding rounding;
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

final class Trace {
  const Trace({
    required this.ast,
    required this.finalResult,
    required this.roundStrategy,
    required this.signature,
  });
  final Ast ast;
  final Rational finalResult;
  final String roundStrategy;
  final String signature;
}

final class Projections {
  const Projections({
    required this.semantic,
    required this.json,
    required this.summary,
    required this.trace,
  });
  final Semantic semantic;
  final String json;
  final String summary;
  final Trace trace;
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

abstract interface class Port {
  String now();
  String newId();
  void emit(String event);
}
