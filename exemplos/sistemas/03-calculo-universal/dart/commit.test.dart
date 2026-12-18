import 'dart:io';

import 'commit.dart';
import 'contract.dart';
import 'hydrate.dart';
import 'json.dart';
import 'test_support.dart';

String golden(String name) => File('golden/$name').readAsStringSync();

String? errorCode(Map<String, Object?> envelope) {
  final error = envelope['error'];
  return error is Map ? error['code'] as String? : null;
}

void test() {
  final result = evaluate(ast.expression);
  expectEq(result.n, BigInt.from(96702579), 'numerador');
  expectEq(result.d, BigInt.from(6400), 'denominador');
  expectEq(roundNbr5891(result, 2), '15.109,78', 'arredondamento NBR 5891');

  final data = projections(ast);
  expect(data != null, 'projeções existem');
  final d = data!;
  final commitEnvelope = ok('commit', d);
  expectEq(
    goldenNormalized(stringify(commitEnvelope)),
    goldenNormalized(golden('commit.json')),
    'golden commit',
  );

  final projectionsMap = (commitEnvelope['data'] as Map)['projections'] as Map;
  final trace = stringify(<String, Object?>{
    'data': <String, Object?>{
      'projections': <String, Object?>{'trace': projectionsMap['trace']},
    },
  });
  final replay = hydrate(trace, policy);
  final doubleReplay = hydrate(trace, policy);
  expect(replay['success'] == true, 'replay aceito');
  expect(doubleReplay['success'] == true, 'segundo replay aceito');
  expectEq(normalized(replay), normalized(doubleReplay), 'replay determinístico');
  expectEq(
    goldenNormalized(stringify(replay)),
    goldenNormalized(golden('replay.json')),
    'golden replay',
  );

  final foreignCtx = Policy(
    sealPolicyId: 'policy.outra.v1',
    encoder: policy.encoder,
    roundStrategy: policy.roundStrategy,
    contextLabel: policy.contextLabel,
    actorHash: policy.actorHash,
  );
  final mismatch = hydrate(trace, foreignCtx);
  expectEq(errorCode(mismatch), 'policy.mismatch', 'política estrangeira recusada');
  expectEq(
    goldenNormalized(stringify(mismatch)),
    goldenNormalized(golden('policy_mismatch.json')),
    'golden policy mismatch',
  );

  final rendered = stringify(<String, Object?>{
    'data': <String, Object?>{
      'projections': <String, Object?>{'semantic': projectionsMap['semantic']},
    },
  }).toLowerCase();
  for (final needle in <String>['@', 'uuid', 'token', 'username', '/home/', '2026-']) {
    expect(!rendered.contains(needle), 'PII: $needle');
  }
  expectEq(policy.actorHash, 'a7f3c9', 'actorHash curto');
  expectEq(roundStrategies.join(','), 'NBR5891', 'estratégias fechadas');
  expect(strategyAllowed('NBR5891'), 'estratégia aceita');
  expect(!strategyAllowed('HALF_UP'), 'estratégia recusada');
  expectEq(fnv1a('calc.v1|A=a7f3c9'), fnv1a('calc.v1|A=a7f3c9'), 'hash determinístico');
  expect(fnv1a('calc.v1|A=a7f3c9') != fnv1a('calc.v1|A=a7f3ca'), 'hash sensível');
  expectEq(errorCode(unmatched()), 'unmatched.operation', 'unmatched');
  expectEq(errorCode(policyMismatch()), 'policy.mismatch', 'policyMismatch');
  expectEq(operations.join(','), 'commit,hydrate', 'operações');
  expectEq(system, 'calculo-universal', 'sistema');

  final unknownStrategy = hydrate('{"roundStrategy":"HALF_UP"}', policy);
  expectEq(errorCode(unknownStrategy), 'schema.invalid', 'estratégia desconhecida');
  final unknownVersion = hydrate(trace.replaceAll('"calc.v1"', '"calc.v2"'), policy);
  expectEq(errorCode(unknownVersion), 'ast.version', 'versão desconhecida');
  final invalidSignature = hydrate(trace.replaceAll('"2eb85872"', '"2eb85873"'), policy);
  expectEq(errorCode(invalidSignature), 'ast.signature', 'assinatura inválida');
}
