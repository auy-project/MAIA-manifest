#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")" || exit 70
cmd="${1:-}"
dart_bin="${DART_BIN:-$(command -v dart || echo "$HOME/.local/opt/dart/bin/dart")}"
run() { "$dart_bin" "$@" 2>/dev/null; }
measure_counts() {
  tests=$(printf '%s\n' "$1" | grep -c '^ok ')
  assertions=$(grep -hEo 'expect(Eq)?\(' *.test.dart | wc -l)
  gates=$(printf '%s\n' "$2" | jq -r '[.. | objects | .gates? | select(. != null)] | map(if type == "array" then length elif type == "object" then keys | length else 0 end) | max // 0')
  printf '%s %s %s\n' "$tests" "$assertions" "$gates"
}

case "$cmd" in
  test)
    run test_runner.dart
    ;;
  verify) ../../../verificar.sh . all ;;
  ctx) ../../../verificar.sh . ctx ;;
  demo)
    run cli.dart commit | jq -c '.data.projections.semantic'
    ;;
  golden)
    run cli.dart commit | jq -S -c '.'
    ;;
  measure)
    started=$(date +%s%3N)
    test_out=$(./run.sh test 2>/dev/null); test_rc=$?
    verify_out=$(./run.sh verify 2>/dev/null); verify_rc=$?
    golden_out=$(./run.sh golden 2>/dev/null)
    counts=$(measure_counts "$test_out" "$verify_out")
    tests=$(printf '%s\n' "$counts" | awk '{print $1}')
    assertions=$(printf '%s\n' "$counts" | awk '{print $2}')
    gates=$(printf '%s\n' "$counts" | awk '{print $3}')
    rc=0
    [ "$(printf '%s' "$golden_out" | jq -S -c .)" = "$(printf '%s' "$(cat golden/commit.json)" | jq -S -c .)" ] || rc=1
    elapsed=$(( $(date +%s%3N) - started ))
    status=pass; [ "$test_rc" -eq 0 ] && [ "$verify_rc" -eq 0 ] && [ "$rc" -eq 0 ] || status=fail
    jq -cn --arg language dart --arg system 03-calculo-universal --arg status "$status" \
      --argjson tests "$tests" --argjson assertions "$assertions" --argjson gates "$gates" \
      --arg golden_sha256 "$(sha256sum golden/commit.json | cut -d' ' -f1)" \
      --argjson elapsed_ms "$elapsed" --arg runner native \
      '{language:$language,system:$system,status:$status,tests:$tests,assertions:$assertions,gates:$gates,golden_sha256:$golden_sha256,elapsed_ms:$elapsed_ms,runner:$runner}'
    ;;
  all)
    ./run.sh test >/dev/null || exit 1
    ./run.sh verify >/dev/null || exit 1
    ./run.sh demo >/dev/null || exit 1
    ./run.sh golden >/dev/null || exit 1
    printf 'all: pass\n' >&2
    ;;
  run)
    run cli.dart "${2:-}"
    ;;
  *)
    printf 'run.sh: all|test|verify|ctx|golden|measure\n' >&2
    exit 2
    ;;
esac
