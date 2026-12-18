import 'dart:convert';
import 'dart:io';

import 'commit.dart';
import 'contract.dart';
import 'hydrate.dart';
import 'json.dart';

Map<String, Object?> dispatch(String verb, String input) {
  if (verb == 'commit') {
    final data = projections(ast);
    return data != null ? ok('commit', data) : unmatched();
  }
  if (verb == 'hydrate') return hydrate(input, policy);
  return unmatched();
}

Future<void> main(List<String> args) async {
  final verb = args.isNotEmpty ? args[0] : '';
  final input = verb == 'hydrate' ? await utf8.decoder.bind(stdin).join() : '';
  final envelope = dispatch(verb, input);
  stdout.write('${const JsonEncoder.withIndent('  ').convert(toJsonValue(envelope))}\n');
  if (envelope['success'] != true) exit(2);
}
