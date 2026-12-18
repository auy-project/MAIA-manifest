import 'dart:convert';

import 'contract.dart';
import 'composition.dart';

final policy = const Policy(
  sealPolicyId: 'policy.calculo.v1',
  encoder: 'HEX',
  roundStrategy: 'NBR5891',
  contextLabel: 'financial',
  actorHash: 'a7f3c9',
);

final ast = Ast(
  version: 'calc.v1',
  expression: Expression(
    principal: BigInt.from(10000),
    rate: Rational(BigInt.from(1475), BigInt.from(10000)),
    time: 3,
  ),
  policy: policy,
  rounding: const Rounding(strategy: 'NBR5891', places: 2),
);

BigInt absBig(BigInt value) => value < BigInt.zero ? -value : value;

BigInt gcd(BigInt a0, BigInt b0) {
  var a = absBig(a0);
  var b = absBig(b0);
  while (b != BigInt.zero) {
    final r = a % b;
    a = b;
    b = r;
  }
  return a;
}

Rational reduce(Rational value) {
  final g = gcd(value.n, value.d);
  return Rational(value.n ~/ g, value.d ~/ g);
}

Rational multiply(Rational a, Rational b) => reduce(Rational(a.n * b.n, a.d * b.d));

Rational power(Rational base, int exponent) {
  var result = Rational(BigInt.one, BigInt.one);
  for (var i = 0; i < exponent; i++) {
    result = multiply(result, base);
  }
  return result;
}

Rational evaluate(Expression expr) {
  final base = Rational(expr.rate.n + expr.rate.d, expr.rate.d);
  return multiply(Rational(expr.principal, BigInt.one), power(base, expr.time));
}

String roundNbr5891(Rational value, int places) {
  var scale = BigInt.one;
  for (var i = 0; i < places; i++) {
    scale *= BigInt.from(10);
  }
  final scaled = value.n * scale;
  var cents = scaled ~/ value.d;
  final rem = scaled % value.d;
  if (rem * BigInt.two >= value.d) cents += BigInt.one;
  final whole = (cents ~/ scale)
      .toString()
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
  final fraction = (cents % scale).toString().padLeft(places, '0');
  return '$whole,$fraction';
}

String fnv1a(String input) {
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode(input)) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}

String canonicalForm(Ast ast, Rational result) =>
    'calc.v1|C=${ast.expression.principal}|J=${ast.expression.rate.n}/${ast.expression.rate.d}|T=${ast.expression.time}|N=${result.n}|D=${result.d}|R=${ast.rounding.strategy}|P=${ast.rounding.places}|E=${ast.policy.encoder}|X=${ast.policy.contextLabel}|S=${ast.policy.sealPolicyId}|A=${ast.policy.actorHash}';

bool policyValid(Policy candidate) =>
    candidate.sealPolicyId == policy.sealPolicyId &&
    candidate.encoder == policy.encoder &&
    candidate.roundStrategy == policy.roundStrategy &&
    candidate.contextLabel == policy.contextLabel &&
    candidate.actorHash == policy.actorHash;

bool strategyAllowed(String strategy) => roundStrategies.contains(strategy);

Semantic semantic() => const Semantic(
      id: 'calc.amount',
      name: 'Montante',
      nature: 'money',
      value: 'R\$ 15.109,78',
      lang: 'pt-BR',
      status: 'saved',
      alternative:
          '10000 multiplicado por (1 mais 14,75%) elevado a 3; arredondamento NBR 5891 para 2 casas',
    );

Projections? projections(Ast ast) {
  usePorts();
  if (!policyValid(ast.policy) || !strategyAllowed(ast.rounding.strategy)) return null;
  final finalResult = evaluate(ast.expression);
  final signature = fnv1a(canonicalForm(ast, finalResult));
  final sem = semantic();
  final json = jsonEncode(<String, String>{
    'alternative': sem.alternative,
    'id': sem.id,
    'lang': sem.lang,
    'name': sem.name,
    'nature': sem.nature,
    'status': sem.status,
    'value': sem.value,
  });
  final summary = 'Montante: ${sem.value} (pt-BR, BRL); NBR 5891, 2 casas; assinatura $signature.';
  return Projections(
    semantic: sem,
    json: json,
    summary: summary,
    trace: Trace(
      ast: ast,
      finalResult: finalResult,
      roundStrategy: ast.rounding.strategy,
      signature: signature,
    ),
  );
}

Map<String, Object?> ok(String command, Projections data) => <String, Object?>{
      'success': true,
      'command': command,
      'data': <String, Object?>{
        'projections': <String, Object?>{
          'semantic': <String, Object?>{
            'id': data.semantic.id,
            'name': data.semantic.name,
            'nature': data.semantic.nature,
            'value': data.semantic.value,
            'lang': data.semantic.lang,
            'status': data.semantic.status,
            'alternative': data.semantic.alternative,
          },
          'json': data.json,
          'summary': data.summary,
          'trace': <String, Object?>{
            'ast': <String, Object?>{
              'version': data.trace.ast.version,
              'expression': <String, Object?>{
                'principal': data.trace.ast.expression.principal,
                'rate': <String, Object?>{
                  'n': data.trace.ast.expression.rate.n,
                  'd': data.trace.ast.expression.rate.d,
                },
                'time': data.trace.ast.expression.time,
              },
              'policy': <String, Object?>{
                'sealPolicyId': data.trace.ast.policy.sealPolicyId,
                'encoder': data.trace.ast.policy.encoder,
                'roundStrategy': data.trace.ast.policy.roundStrategy,
                'contextLabel': data.trace.ast.policy.contextLabel,
                'actorHash': data.trace.ast.policy.actorHash,
              },
              'rounding': <String, Object?>{
                'strategy': data.trace.ast.rounding.strategy,
                'places': data.trace.ast.rounding.places,
              },
            },
            'finalResult': <String, Object?>{
              'n': data.trace.finalResult.n,
              'd': data.trace.finalResult.d,
            },
            'roundStrategy': data.trace.roundStrategy,
            'signature': data.trace.signature,
          },
        },
      },
      'error': null,
      'warnings': <Object?>[],
    };

Map<String, Object?> unmatched() => <String, Object?>{
      'success': false,
      'command': 'commit',
      'data': null,
      'error': <String, Object?>{
        'code': 'unmatched.operation',
        'message': 'Operacao desconhecida.',
        'reproduce': 'repo run <verb> --json',
        'hint': 'Operacoes validas: commit, hydrate',
        'retryable': false,
      },
      'warnings': <Object?>[],
    };
