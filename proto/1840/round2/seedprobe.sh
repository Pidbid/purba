#!/usr/bin/env bash
# Run each seed of the second rating on each version before the raters do, side by side, each on
# ports of its own, and print the lines that the seed changes.
# $1 = the eval folder of build_blind.sh, whose first rater's folders and venvs
# it copies and reads; it writes under mktemp and ends each server it leaks.
set -uo pipefail
E=$1
H="$(cd "$(dirname "$0")" && pwd)"
key=$(grep '^rater1 ' "${H}/KEY.txt")
letter() { sed -E "s/.* $1=([A-Z]).*/\1/" <<<"${key}"; }
W="$(mktemp -d)"
one() { # $1 = the name, $2 = the kind, $3 = the folder, $4 = the seed, $5 = the port
  local d="${W}/$1-$4" run code=0
  cp -r "$3" "${d}"
  grep -rl --include='*.py' 60123 "${d}" | xargs -r sed -i "s/60123/$5/g"
  run=$(sed -n 's/^    //p' "${d}/RUN.md")
  "${E}/venv-rater1/bin/python" "${H}/../ratings/seed.py" "${d}" "$2" "$4" "$(($5 + 1))"
  (cd "${d}" && timeout 50 bash -c "${run} tests/activesoup/test_forms.py") >"${d}/out" 2>&1 </dev/null || code=$?
  echo "exit ${code}" >>"${d}/out"
}
port=41000
for seed in 1 2 3 4; do
  for v in "pytest pytest ORIGINAL_pytest" "oxitest oxitest PORT_$(letter oxitest)" \
    "C purba PORT_$(letter C)" "D purba PORT_$(letter D)"; do
    read -r name kind folder <<<"${v}"
    port=$((port + 10))
    one "${name}" "${kind}" "${E}/blind/rater1/${folder}" "${seed}" "${port}" &
  done
done
wait
pkill -f 'http.server 41[0-9]{3} --bind 127.0.0.1'
for seed in 1 2 3 4; do
  for name in pytest oxitest C D; do
    echo "== seed ${seed}, ${name}"
    grep -E 'Warning|project error|error|[0-9]+ (passed|cases)|^exit' "${W}/${name}-${seed}/out" |
      grep -v 'WARNING: This is a development server' |
      sed -E "s#${W}/[^/]*/##g; s#/home/[^ ]*/lib/python3.12/#…/#g; s#${E}/venv[^/]*/lib/python3.12/site-packages/#…/#g" | head -8
  done
done
rm -rf "${W}"
