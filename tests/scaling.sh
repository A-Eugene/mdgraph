#!/usr/bin/env bash
# Checks find, map, recall, new --standing and the guard's read rules on a throwaway graph,
# by words alone, then by words and meaning when the embedding model is installed.
set -u
M=$(readlink -f "$(dirname "$0")/../skills/mdgraph/bin/mdgraph")
PY=${MDGRAPH_PYTHON:-$HOME/.local/share/mdgraph/venv/bin/python}
MODELS=${XDG_CACHE_HOME:-$HOME/.cache}/mdgraph/models
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME=$T MDGRAPH_REGISTRY=$T/reg.txt TMPDIR=$T MDGRAPH_PYTHON=$T/none XDG_CACHE_HOME=$T/cache
D=$T/Projects/demo; mkdir -p "$D/.mdgraph"; cd "$D"
fail=0; ok() { "$@" || { echo "FAIL: $*"; fail=1; }; }
$M new mnq-night-sizing "MNQ night sized by predicted volatility" <<<'body says target once' >/dev/null
$M new --standing operator-scope "Operator decided futures and CFD prop only" <<<'scope' >/dev/null
$M new --standing old-rule "A rule" <<<'x' >/dev/null
$M new fix-rule "Fixes [[old-rule]]" <<<'[[old-rule]]' >/dev/null
$M correct old-rule fix-rule >/dev/null
ok grep -q '^mnq-night-sizing' <<<"$($M find volatility target)"
ok test "$($M find rule | cut -f1)" = "$(printf 'fix-rule\n  corrects old-rule')"
ok test "$($M find rule | cut -f1)" = "$($M find rules | cut -f1)"
ok grep -q '^standing: true' .mdgraph/fix-rule.md
ok test -z "$($M find zzzqqq 2>/dev/null)"
$M find zzzqqq 2>/dev/null; ok test $? = 1
$M find how many contracts to hold overnight 2>/dev/null; ok test $? = 1
ok grep -q '^operator-scope' <<<"$($M map)"
ok test "$($M find 'volatility target | futures scope' | cut -f1 | head -2 | tr '\n' ' ')" = "mnq-night-sizing operator-scope "
ok test -z "$($M map | grep '^old-rule')"
ok grep -q '^fix-rule' <<<"$($M map)"
printf -- '---\ndescription: d\ndate: 2026-01-01\nStanding: True\n---\n' > .mdgraph/caps.md
ok grep -q 'caps.md' <<<"$($M check)"
$M check --fix >/dev/null; ok grep -q '^standing: true$' .mdgraph/caps.md
printf 'volatility target -> mnq-night-sizing\nzzz -> operator-scope\n' > .mdgraph/RECALL
ok test "$($M recall | tail -1)" = "recall: 1 of 2 entries found by find, ranked by words only in 2 searches"
printf -- '---\ndescription: Vol target in [[mnq-night-sizing]]\ndate: 2026-01-01\n---\nvol sizing, `vol_x`, src/vol.py, VOL\n```\nvol = 1\n```\nvol again, incl. this\n' > .mdgraph/abbrev.md
ok grep -q '^abbrev.md:2' <<<"$($M doctor vol)"
ok test "$($M doctor vol | grep -c abbrev.md)" = 3
printf 'abbrev.md:2\tvol\tvolatility\nabbrev.md:5\tvol\tvolatility\nabbrev.md:9\tincl\tincluding\n' | $M doctor --apply >/dev/null
ok test "$(sed -n 9p .mdgraph/abbrev.md)" = 'vol again, including this'
ok test "$(sed -n 2p .mdgraph/abbrev.md)" = 'description: Volatility target in [[mnq-night-sizing]]'
ok test "$(sed -n 5p .mdgraph/abbrev.md)" = 'volatility sizing, `vol_x`, src/vol.py, volatility'
ok test "$(sed -n 7p .mdgraph/abbrev.md)" = 'vol = 1'
printf 'abbrev.md:7\tvol\tvolatility\n' | $M doctor --apply >/dev/null 2>&1; ok test $? = 1
rm .mdgraph/abbrev.md
guard() {  # guard <session> <bash command>: runs the read, then reports whether a write is refused
  local j; j() { perl -MJSON::PP -e 'print encode_json({tool_name=>$ARGV[0], session_id=>$ARGV[1], cwd=>$ARGV[2], tool_input=>{command=>$ARGV[3], file_path=>$ARGV[4]}})' "$@"; }
  j Bash "$1" "$D" "$2" "" | $M hook guard >/dev/null
  [ -n "$(j Write "$1" "$D" "" "$D/x.txt" | $M hook guard)" ] && echo refused || echo allowed
}
ok test "$(guard s1 'mdgraph index zzz')" = refused
ok test "$(guard s2 'mdgraph index')" = allowed
ok test "$(guard s3 'mdgraph -g demo map; ls')" = allowed
ok test "$(guard s4 'mdgraph find')" = refused
ok test "$(guard s5 'mdgraph find night')" = refused
ok test "$(guard s6 "grep description $D/.mdgraph/nothing.md")" = refused
if [ -x "$PY" ] && [ -d "$MODELS" ]; then
  export MDGRAPH_PYTHON=$PY; mkdir -p "$T/cache/mdgraph"; ln -s "$MODELS" "$T/cache/mdgraph/models"
  ok test "$($M find how many contracts to hold overnight | head -1 | cut -f1)" = mnq-night-sizing
  ok test "$($M recall | tail -1)" = "recall: 2 of 2 entries found by find, ranked by words and meaning in 2 searches"
  echo 'body edited' >> .mdgraph/mnq-night-sizing.md; $M find night >/dev/null
  cached=$("$PY" -c 'import glob, numpy; print(*sorted(numpy.load(glob.glob("'"$T"'/cache/mdgraph/*.npz")[0])["hashes"]))')
  ok test "$cached" = "$(sha1sum .mdgraph/*.md | cut -d' ' -f1 | sort | tr '\n' ' ' | sed 's/ $//')"
else
  echo "skipped the meaning tests: no Python with fastembed at $PY, or no model in $MODELS"
fi
[ $fail = 0 ] && echo "all passed"
exit $fail
