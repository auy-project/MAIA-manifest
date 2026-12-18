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
    run main.dart semantic
    ;;
  golden)
    cat golden/issue_invoice.json golden/add_discount.json golden/cancel_invoice.json golden/unmatched.json
    ;;
  measure)
    started=$(date +%s%3N)
    test_out=$(./run.sh test 2>/dev/null); test_rc=$?
    ver_out=$(./run.sh verify 2>/dev/null); ver_rc=$?
    counts=$(measure_counts "$test_out" "$ver_out")
    tests=$(printf '%s\n' "$counts" | awk '{print $1}')
    assertions=$(printf '%s\n' "$counts" | awk '{print $2}')
    gates=$(printf '%s\n' "$counts" | awk '{print $3}')
    rc=0
    for v in issue_invoice add_discount cancel_invoice; do
      run main.dart run "$v" > "/tmp/fat-dart-$v.json"
      cmp -s "/tmp/fat-dart-$v.json" "golden/$v.json" || rc=1
    done
    elapsed=$(( $(date +%s%3N) - started ))
    status=pass; [ "$test_rc" -eq 0 ] && [ "$ver_rc" -eq 0 ] && [ "$rc" -eq 0 ] || status=fail
    run main.dart measure "$started" "$tests" "$assertions" "$gates" | jq --arg status "$status" '.status = $status'
    ;;
  all)
    ./run.sh test >/dev/null || exit 1
    ./run.sh verify >/dev/null || exit 1
    ./run.sh demo >/dev/null || exit 1
    ./run.sh golden >/dev/null || exit 1
    ./run.sh measure >/dev/null || exit 1
    printf 'all: pass\n' >&2
    ;;
  run)
    run main.dart run "${2:-}"
    ;;
  *)
    printf 'run.sh: all|test|verify|ctx|golden|measure\n' >&2
    exit 2
    ;;
esac
