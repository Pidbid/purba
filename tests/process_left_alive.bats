#   the decision:
# docs/decisions/purba-ends-each-child-that-the-process-of-a-case-leaves-alive.md
#   the decision, in docs/decisions: a load that leaves a process alive makes each
#   test load its module. Its name is too long for a line.
#
# A process that a case or a load leaves alive, in the modules of
# tests/process_left_alive. Each test runs a copy of that folder, since each module
# writes the pid of each process that it starts to the file `pids`. Each process
# lives 20 seconds when nothing ends it. Each case matches the exit code and the
# whole stdout and stderr, and `N` stands for each pid.
#
# bash 3.2 on macOS fails a test at a `[[ ]]` only on its last line, so `run -N`
# checks each exit code, and `|| false` ends each other check.
# https://bats-core.readthedocs.io/en/stable/gotchas.html#or-did-not-fail-my-test

: "${BATS_TEST_DIRNAME:?set by bats}"
bats_require_minimum_version 1.5.0

setup() {
  cp -R "${BATS_TEST_DIRNAME}/process_left_alive/." "${BATS_TEST_TMPDIR:?set by bats}"
  cd "${BATS_TEST_TMPDIR}" || return
  export PYTHONPATH=.
}

# Ends what a failed test left.
teardown() {
  local file pid
  for file in pids chain; do
    [[ -e "${file}" ]] || continue
    while read -r pid; do
      kill -KILL "${pid}" 2>/dev/null || true
    done <"${file}"
  done
}

# Whether `output` is the text on stdin, with `N` in place of each pid, and no path
# of Python's `subprocess`.
prints() {
  local shown
  shown=$(
    sed -E 's/(pid|subprocess) [0-9]+/\1 N/g; s/\([^ ]*subprocess\.py:[0-9]+\)$/(subprocess.py)/' \
      <<<"${output}"
  )
  diff -u - <(printf '%s\n' "${shown}")
}

# Whether the file <file> holds <count> pids, and each of those processes ended.
# The one that adopts a process can take its status a moment after the run.
gone() {
  local file=$1 count=$2 pid tries
  while read -r pid; do
    count=$((count - 1))
    for ((tries = 0; tries < 100; tries++)); do
      kill -0 "${pid}" 2>/dev/null || continue 2
      sleep 0.05
    done
    echo "the process ${pid} is alive"
    return 1
  done <"${file}"
  [[ "${count}" -eq 0 ]]
}

# Skips a test of a process whose parent ended, which purba sees on Linux alone.
on_linux() {
  local system
  system=$(uname)
  [[ "${system}" == Linux ]] || skip "purba sees only its own children on ${system}"
}

@test "a case that leaves a process alive keeps its outcome, and purba ends the process" {
  run -1 --separate-stderr purba test_left.py

  local left='project error: [process-left-alive] the case left a process alive'
  left+=' (pid N: sleep 20), which is ended'
  prints <<LINES || false
test_left.py::test_passes passed
test_left.py::test_passes ${left}
test_left.py::test_fails failed
    assert got == 8001
      expected  8001
      reading   8002
test_left.py::test_fails ${left}
test_left.py::test_later passed
3 cases: 2 passed, 1 failed; 2 project errors
rerun 1 failed: purba @.purba/failed.q
LINES
  [[ -z "${stderr}" ]] || false
  local named
  named=$(sed -nE 's/.*\(pid ([0-9]+): .*/\1/p' <<<"${output}")
  diff pids - <<<"${named}" || false
  gone pids 2
}

@test "the processes that a case leaves alive share one line" {
  run -4 --separate-stderr purba test_several.py

  prints <<LINES || false
test_several.py::test_takes passed
test_several.py::test_takes project error: [process-left-alive] \
the case left 2 processes alive (pid N: sleep 20; pid N: sleep 20), which are ended
1 case: 1 passed; 1 project error
LINES
  [[ -z "${stderr}" ]] || false
  gone pids 2
}

@test "a process that ends within the wait gives no line" {
  run -0 --separate-stderr purba test_ends.py

  prints <<'LINES' || false
test_ends.py::test_stops passed
1 case: 1 passed
LINES
  [[ -z "${stderr}" ]] || false
  gone pids 1
}

# A thread ends the `sleep 20` some 20 ms after the test ended.
@test "the check waits for a process that a thread ends, and not for one that lives 2 seconds" {
  run -4 --separate-stderr purba test_wait_limit.py

  prints <<LINES || false
test_wait_limit.py::test_stops passed
test_wait_limit.py::test_stops project error: [process-left-alive] \
the case left a process alive (pid N: sleep 2), which is ended
1 case: 1 passed; 1 project error
LINES
  [[ -z "${stderr}" ]] || false
  gone pids 2
}

@test "a stock that stops its process gives no line" {
  run -0 --separate-stderr purba test_stock.py

  prints <<'LINES' || false
test_stock.py::test_takes passed
1 case: 1 passed
LINES
  [[ -z "${stderr}" ]] || false
  gone pids 1
}

@test "a build that raises still ends the process of an earlier fixture" {
  run -4 --separate-stderr purba test_build.py

  prints <<LINES || false
test_build.py::test_takes project error: client raised ConnectionError: refused
    raised in client() at test_build.py:11
test_build.py::test_takes project error: [process-left-alive] \
the case left a process alive (pid N: sleep 20), which is ended
1 case: 1 blocked; 2 project errors
rerun 1 blocked: purba @.purba/failed.q
LINES
  [[ -z "${stderr}" ]] || false
  gone pids 1
}

# Each process of the chain is the child of the one before, so purba sees the
# next one only once the one before ended.
@test "a process that ignores SIGTERM is ended, and on Linux so is each process below it" {
  touch chain
  cat >chain.sh <<'SCRIPT'
trap '' TERM
echo $$ >>chain
if [ "$1" -gt 0 ]; then
  sh chain.sh $(($1 - 1)) &
else
  sleep 20 &
  echo $! >>chain
fi
wait
SCRIPT

  run -4 --separate-stderr purba test_ignores.py

  prints <<LINES || false
test_ignores.py::test_takes passed
test_ignores.py::test_takes project error: [process-left-alive] \
the case left a process alive (pid N: sh chain.sh 3), which is ended
1 case: 1 passed; 1 project error
LINES
  [[ -z "${stderr}" ]] || false
  gone pids 1 || false
  on_linux
  gone chain 5
}

@test "a double fork of a case is a child of the case, on Linux" {
  on_linux

  run -4 --separate-stderr purba test_double_fork.py

  prints <<LINES || false
test_double_fork.py::test_takes passed
test_double_fork.py::test_takes project error: [process-left-alive] \
the case left a process alive (pid N: sleep 20), which is ended
1 case: 1 passed; 1 project error
LINES
  [[ -z "${stderr}" ]] || false
  gone pids 1
}

@test "os.wait() reads the same in a case and in its replay, on Linux" {
  on_linux

  run -0 --separate-stderr purba test_wait.py

  prints <<'LINES' || false
test_wait.py::test_waits passed
1 case: 1 passed
LINES
  [[ -z "${stderr}" ]]
}

@test "a multiprocessing.Process that is no daemon does not hold the run" {
  SECONDS=0
  run -4 --separate-stderr purba test_multiprocessing.py

  ((SECONDS < 10)) || false
  prints <<LINES || false
test_multiprocessing.py::test_takes passed
test_multiprocessing.py::test_takes project error: [process-left-alive] \
the case left a process alive (pid N: a fork of the case's process), which is ended
1 case: 1 passed; 1 project error
LINES
  [[ -z "${stderr}" ]] || false
  gone pids 1
}

@test "a thread that reads the output of a process does not hold the run" {
  SECONDS=0
  run -4 --separate-stderr purba test_reader.py

  ((SECONDS < 10)) || false
  prints <<LINES || false
test_reader.py::test_takes passed
test_reader.py::test_takes project error: [process-left-alive] \
the case left a process alive (pid N: sleep 20), which is ended
1 case: 1 passed; 1 project error
LINES
  [[ -z "${stderr}" ]] || false
  gone pids 1
}

# purba ends no process that a replay leaves, so only the first one is gone.
@test "a case that leaves a process alive still replays its later expectations" {
  run -4 --separate-stderr purba test_replayed.py

  prints <<LINES || false
test_replayed.py::test_differs project error: [readings-differ] assert len(ports) == 0 \
holds after the expectations before it, and not when read alone
test_replayed.py::test_differs project error: [process-left-alive] \
the case left a process alive (pid N: sleep 20), which is ended
1 case: 1 blocked; 2 project errors
rerun 1 blocked: purba @.purba/failed.q
LINES
  [[ -z "${stderr}" ]] || false
  head -n 1 pids >first
  gone first 1
}

# Python gives 0 for a process whose status something else took.
@test "an atexit function still gets the status of a process that ended" {
  run -0 --separate-stderr purba test_atexit.py

  prints <<'LINES' || false
test_atexit.py::test_ends passed
1 case: 1 passed
LINES
  [[ -z "${stderr}" ]] || false
  diff status - <<<3
}

@test "an atexit function still gets the status of a process that purba ended" {
  run -4 --separate-stderr purba test_status.py

  prints <<LINES || false
test_status.py::test_leaves passed
test_status.py::test_leaves project error: [process-left-alive] \
the case left a process alive (pid N: sleep 20), which is ended
1 case: 1 passed; 1 project error
LINES
  [[ -z "${stderr}" ]] || false
  diff status - <<<-15
}

# `poll` gives 0 for a process of another process, so each test passes only when
# its own process loaded the module.
@test "a load that leaves a process alive makes each test load it, and each gets the load's line" {
  run -4 --separate-stderr purba test_load.py

  local left='project error: [process-left-alive] the load of test_load.py left a process'
  left+=' alive in the case (pid N: sleep 20), which is ended'
  prints <<LINES || false
test_load.py::test_one passed
test_load.py::test_one ${left}
test_load.py::test_two passed
test_load.py::test_two ${left}
2 cases: 2 passed; 2 project errors
LINES
  [[ -z "${stderr}" ]] || false
  gone pids 3
}

# The `atexit` function of `multiprocessing` waits for the process of the load.
@test "a load that leaves a multiprocessing.Process does not hold the run" {
  SECONDS=0
  run -4 --separate-stderr purba test_load_multiprocessing.py

  ((SECONDS < 10)) || false
  prints <<LINES || false
test_load_multiprocessing.py::test_one passed
test_load_multiprocessing.py::test_one project error: [process-left-alive] \
the load of test_load_multiprocessing.py left a process alive in the case \
(pid N: a fork of the case's process), which is ended
1 case: 1 passed; 1 project error
LINES
  [[ -z "${stderr}" ]] || false
  gone pids 2
}

@test "a double fork of a load is a process that the load left, on Linux" {
  on_linux

  run -4 --separate-stderr purba test_load_double_fork.py

  prints <<LINES || false
test_load_double_fork.py::test_one passed
test_load_double_fork.py::test_one project error: [process-left-alive] \
the load of test_load_double_fork.py left a process alive in the case \
(pid N: sleep 20), which is ended
1 case: 1 passed; 1 project error
LINES
  [[ -z "${stderr}" ]] || false
  gone pids 2
}

@test "the processes of the load and one of the test share one line" {
  run -4 --separate-stderr purba test_load_and_case.py

  local left='[process-left-alive] the load of test_load_and_case.py left 2 processes alive in'
  left+=' the case (pid N: sleep 20; pid N: sleep 20), which are ended; the case left a'
  left+=' process alive (pid N: sleep 19), which is ended'
  prints <<LINES || false
test_load_and_case.py::test_starts passed
test_load_and_case.py::test_starts project error: ${left}
1 case: 1 passed; 1 project error
LINES
  [[ -z "${stderr}" ]] || false
  gone pids 5
}

@test "a load that fails leaves no process alive, and prints no line of it" {
  run -4 --separate-stderr purba test_load_raises.py

  prints <<'LINES' || false
test_load_raises.py project error: ConnectionError: refused
test_load_raises.py::test_one blocked: test_load_raises.py did not load
1 case: 1 blocked; 1 project error
rerun 1 blocked: purba @.purba/failed.q
LINES
  [[ -z "${stderr}" ]] || false
  gone pids 1
}

# The first load leaves a process, so the test's own process loads the module again.
@test "a load that fails only in the test's process gives the line of its process too" {
  run -4 --separate-stderr purba test_load_raises_later.py

  prints <<LINES || false
test_load_raises_later.py::test_one project error: ConnectionError: refused
test_load_raises_later.py::test_one project error: [process-left-alive] \
the load of test_load_raises_later.py left a process alive in the case \
(pid N: sleep 20), which is ended
1 case: 1 blocked; 2 project errors
rerun 1 blocked: purba @.purba/failed.q
LINES
  [[ -z "${stderr}" ]] || false
  gone pids 2
}

@test "a case that a changed stock blocks prints no line, and the process of its load is ended" {
  run -4 --separate-stderr purba test_blocked.py

  prints <<LINES || false
test_blocked.py::test_changes passed
test_blocked.py::test_changes project error: [stock-left-changed] \
Drawer after restore at test_blocked.py:14
    expected  ()
    reading   (1,)
test_blocked.py::test_changes project error: [process-left-alive] \
the load of test_blocked.py left a process alive in the case (pid N: sleep 20), which is ended
test_blocked.py::test_takes blocked: test_blocked.py::test_changes left Drawer changed
2 cases: 1 passed, 1 blocked; 2 project errors
rerun 1 blocked: purba @.purba/failed.q
LINES
  [[ -z "${stderr}" ]] || false
  gone pids 3
}

# The warning ends with the place in `subprocess`, which depends on the Python.
@test "a fixture that keeps no handle gives the line of its warning and the line of its process" {
  run -4 --separate-stderr purba test_no_handle.py

  prints <<LINES || false
test_no_handle.py::test_takes project error: [unexpected-warning] line 7 of helper gave \
ResourceWarning: subprocess N is still running (subprocess.py)
test_no_handle.py::test_takes project error: [process-left-alive] \
the case left a process alive (pid N: sleep 20), which is ended
1 case: 1 blocked; 2 project errors
rerun 1 blocked: purba @.purba/failed.q
LINES
  [[ -z "${stderr}" ]] || false
  [[ "${output}" =~ pid\ ([0-9]+) ]] || false
  echo "${BASH_REMATCH[1]}" >pids
  gone pids 1
}
