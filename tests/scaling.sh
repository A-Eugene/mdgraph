#!/usr/bin/env bash
# Checks find, map, recall, new --standing and the guard's read rules on a throwaway graph.
set -u
M=$(readlink -f "$(dirname "$0")/../skills/mdgraph/bin/mdgraph")
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME=$T MDGRAPH_REGISTRY=$T/reg.txt TMPDIR=$T
D=$T/Projects/demo; mkdir -p "$D/.mdgraph"; cd "$D"
fail=0; ok() { "$@" || { echo "FAIL: $*"; fail=1; }; }
$M new mnq-night-sizing "MNQ night sized by predicted volatility" <<<'body says target once' >/dev/null
$M new --standing operator-scope "Operator decided futures and CFD prop only" <<<'scope' >/dev/null
$M new --standing old-rule "A rule" <<<'x' >/dev/null
$M new fix-rule "Fixes [[old-rule]]" <<<'[[old-rule]]' >/dev/null
$M correct old-rule fix-rule >/dev/null
ok grep -q '^mnq-night-sizing' <<<"$($M find volatility target)"
ok grep -q '^  corrected by fix-rule' <<<"$($M find rule)"
ok grep -q '^operator-scope' <<<"$($M map)"
ok test -z "$($M map | grep '^old-rule')"
printf 'volatility target -> mnq-night-sizing\nzzz -> operator-scope\n' > .mdgraph/RECALL
ok test "$($M recall | tail -1)" = "recall: 1 of 2 entries found in the top 15"
guard() {  # guard <session> <bash command>: runs the read, then reports whether a write is refused
  local j; j() { perl -MJSON::PP -e 'print encode_json({tool_name=>$ARGV[0], session_id=>$ARGV[1], cwd=>$ARGV[2], tool_input=>{command=>$ARGV[3], file_path=>$ARGV[4]}})' "$@"; }
  j Bash "$1" "$D" "$2" "" | $M hook guard >/dev/null
  [ -n "$(j Write "$1" "$D" "" "$D/x.txt" | $M hook guard)" ] && echo refused || echo allowed
}
ok test "$(guard s1 'mdgraph index zzz')" = refused
ok test "$(guard s2 'mdgraph index')" = allowed
ok test "$(guard s3 'mdgraph -g demo map; ls')" = allowed
ok test "$(guard s4 'mdgraph find')" = refused
ok test "$(guard s5 'mdgraph find night')" = allowed
[ $fail = 0 ] && echo "all passed"
exit $fail
