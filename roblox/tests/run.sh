#!/bin/bash
# Runs tests side by side and gives one line for each. Usage: tests/run.sh t1 t2 "t7 golf"
# LUNE is the lune program to use, and LIM the most seconds to give each test.
cd "$(dirname "$0")/.." || exit 1
OUT=$(mktemp -d)
export OUT
one() {
  f="$OUT/$1_$2.txt"
  timeout "${LIM:-600}" "${LUNE:-lune}" run "tests/$1.luau" $2 > "$f" 2>&1
  echo "exit $?" >> "$f"
}
export -f one
printf '%s\n' "$@" | xargs -P 4 -I{} bash -c 'set -- {}; one $1 $2'
bad=0
for f in "$OUT"/*; do
  echo "$(basename "$f" .txt): $(tail -1 "$f"), $(grep -c '  FAIL' "$f") failed"
  grep '  FAIL' "$f" | cut -c1-300
  grep -q '^exit 0$' "$f" || bad=1
done
echo "Full results are in $OUT"
exit $bad
