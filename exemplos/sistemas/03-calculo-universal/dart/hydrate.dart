import 'commit.dart';
import 'contract.dart';

Map<String, Object?> failure(String code, String message, String reproduce, String hint) =>
    <String, Object?>{
      'success': false,
      'command': 'hydrate',
      'data': null,
      'error': <String, Object?>{
        'code': code,
        'message': message,
        'reproduce': reproduce,
        'hint': hint,
        'retryable': false,
      },
      'warnings': <Object?>[],
    };

Map<String, Object?> policyMismatch() => failure(
      'policy.mismatch',
      'Politica selada divergente.',
      'repo run hydrate --json',
      'Use a politica selada do traco.',
    );

String? field(String json, String name) {
  final needle = '"$name":';
  var from = 0;
  while (true) {
    final index = json.indexOf(needle, from);
    if (index < 0) return null;
    final rest = json.substring(index + needle.length);
    final quote = rest.indexOf('"');
    if (quote < 0) {
      from = index + needle.length;
      continue;
    }
    final value = rest.substring(quote + 1);
    final end = value.indexOf('"');
    if (end >= 0) return value.substring(0, end);
    from = index + needle.length;
  }
}

BigInt? integerField(String json, String name) {
  final needle = '"$name":';
  final index = json.indexOf(needle);
  if (index < 0) return null;
  final match = RegExp(r'^-?\d+').firstMatch(json.substring(index + needle.length));
  return match == null ? null : BigInt.parse(match.group(0)!);
}

Policy? tracePolicy(String json) {
  final sealPolicyId = field(json, 'sealPolicyId');
  final encoder = field(json, 'encoder');
  final roundStrategy = field(json, 'roundStrategy');
  final contextLabel = field(json, 'contextLabel');
  final actorHash = field(json, 'actorHash');
  if (sealPolicyId == null ||
      encoder == null ||
      roundStrategy == null ||
      contextLabel == null ||
      actorHash == null) {
    return null;
  }
  return Policy(
    sealPolicyId: sealPolicyId,
    encoder: encoder,
    roundStrategy: roundStrategy,
    contextLabel: contextLabel,
    actorHash: actorHash,
  );
}

bool policiesEqual(Policy a, Policy b) =>
    a.sealPolicyId == b.sealPolicyId &&
    a.encoder == b.encoder &&
    a.roundStrategy == b.roundStrategy &&
    a.contextLabel == b.contextLabel &&
    a.actorHash == b.actorHash;

Ast? traceAst(String json, Policy tracePolicyValue) {
  final principal = integerField(json, 'principal');
  final n = integerField(json, 'n');
  final d = integerField(json, 'd');
  final time = integerField(json, 'time');
  final strategy = field(json, 'strategy');
  final places = integerField(json, 'places');
  final version = field(json, 'version');
  if (principal == null || n == null || d == null || time == null || d == BigInt.zero) {
    return null;
  }
  if (strategy == null || places == null || version != ast.version) return null;
  if (strategy != tracePolicyValue.roundStrategy) return null;
  return Ast(
    version: ast.version,
    expression: Expression(
      principal: principal,
      rate: Rational(n, d),
      time: time.toInt(),
    ),
    policy: tracePolicyValue,
    rounding: Rounding(strategy: strategy, places: places.toInt()),
  );
}

Map<String, Object?> hydrate(String json, [Policy? ctx]) {
  final current = ctx ?? policy;
  final strategy = field(json, 'roundStrategy');
  if (strategy == null) {
    return failure(
      'schema.invalid',
      'Traco sem estrategia de arredondamento.',
      'repo run hydrate --json',
      'Reemita o traco com roundStrategy explicito.',
    );
  }
  if (!strategyAllowed(strategy)) {
    return failure(
      'schema.invalid',
      'Estrategia de arredondamento nao reconhecida.',
      'repo run hydrate --json',
      'Use NBR5891.',
    );
  }
  if (field(json, 'version') != ast.version ||
      field(json, 'strategy') != ast.rounding.strategy ||
      integerField(json, 'places') == null) {
    return failure(
      'ast.version',
      'Schema da AST desconhecido.',
      'repo run hydrate --json',
      'Use o schema calc.v1.',
    );
  }
  final tracePolicyValue = tracePolicy(json);
  if (tracePolicyValue == null) {
    return failure(
      'schema.invalid',
      'Politica selada ausente do traco.',
      'repo run hydrate --json',
      'Reemita o traco com a politica selada completa.',
    );
  }
  if (!policiesEqual(tracePolicyValue, policy)) return policyMismatch();
  final signature = field(json, 'signature');
  if (signature == null) {
    return failure(
      'schema.invalid',
      'Traco sem assinatura.',
      'repo run hydrate --json',
      'Reemita o traco com assinatura.',
    );
  }
  final expected = fnv1a(canonicalForm(
    Ast(
      version: ast.version,
      expression: ast.expression,
      policy: tracePolicyValue,
      rounding: ast.rounding,
    ),
    evaluate(ast.expression),
  ));
  if (signature != expected) {
    return failure(
      'ast.signature',
      'Assinatura da AST divergente.',
      'repo run hydrate --json',
      'Reemita o traco com a assinatura da politica selada.',
    );
  }
  if (!policiesEqual(current, tracePolicyValue)) return policyMismatch();
  final traced = traceAst(json, tracePolicyValue);
  if (traced == null) {
    return failure(
      'schema.invalid',
      'AST do traco invalida.',
      'repo run hydrate --json',
      'Reemita o traco com AST completa.',
    );
  }
  final replay = projections(traced);
  return replay != null ? ok('hydrate', replay) : policyMismatch();
}
