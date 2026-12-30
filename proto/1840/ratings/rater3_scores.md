# Criterion 8, "what the line tells", on `tests/activesoup/test_forms.py`

I put seeds 1 and 2 in a new fixture that `test_can_submit_form_without_explicit_method` takes, and seed 3 in `LocalWebServer.stop`. Every version has a counterpart of each seed, so no cell is "no fault". The purba file was selected with `purba 'path(tests/activesoup/test_forms.py)'`.

## 1. Scores

| Version | Seed 1: server not stopped | Seed 2: deprecated call | Seed 3: clean-up leaks a file |
|---|---|---|---|
| ORIGINAL_pytest | 1 | 5 | 1 |
| PORT_F (oxitest) | 2 | 3 | 1 |
| PORT_H | 2 | 4 | 3 |
| PORT_M | 3 | 5 | 4 |
| PORT_T | 4 | 5 | 4 |

## 2. Evidence for each seed

**ORIGINAL_pytest**
- Seed 1: `5 passed in 1.10s`, exit 0, no warning. The server on 62124 stayed alive. There was nothing to follow; the second run was the same.
- Seed 2: exit 0. Under the test's name: `…/activesoup/conftest.py:146: DeprecationWarning: datetime.datetime.utcnow() is deprecated … Use … datetime.datetime.now(datetime.UTC).`, then the source line. I made that change: the warning went, `5 passed`.
- Seed 3: `5 passed`, exit 0, no warning. Nothing to follow; the second run was the same.

**PORT_F**
- Seed 1: exit 0, `3 passed · 2 warnings`. Under the test's name: `ResourceWarning: subprocess 2878786 is still running`. No fixture, file or line. I kept the process and stopped it in a finalizer: the warning went and the server ended.
- Seed 2: exit 0. Under the test's name: `DeprecationWarning: datetime.datetime.utcnow() is deprecated … Use … now(datetime.UTC).` No fixture, file or line. I made that change: the warning went.
- Seed 3: exit 0, `4 passed · 1 warning`. That warning is the port's own `fork()` warning, which the unseeded run also gives. Nothing on the leak; the second run was the same.

**PORT_H**
- Seed 1: exit 4. `…explicit_method project error: [unexpected-warning] the build of its inputs gave ResourceWarning: subprocess 2878959 is still running (/home/…/subprocess.py:1127), and a test expects a warning by warns`. The only file and line are in Python's library.
  - Followed the tail (a `warns` in the test): still exit 4, same fault, plus six `[second-path] line 188 did not run…` faults.
  - Followed the cause (a stock whose `discard` stops the process): `5 passed`, exit 0, server ended.
- Seed 2: exit 4. `the build of its inputs gave DeprecationWarning: … Use … now(datetime.UTC). (tests/activesoup/test_forms.py:151), and a test expects a warning by warns`. Line 151 is the right line.
  - Followed the tail: still exit 4, plus six `[second-path]` faults.
  - Followed Python's text: `5 passed`.
- Seed 3: exit 4, all 5 cases blocked. `the undo of its stocks gave ResourceWarning: unclosed file <… name='…/localwebserver.log' …> (tests/activesoup/test_forms.py:134), and a test expects a warning by warns`. Line 134 is the `open`.
  - Followed the tail in one test: still 5 blocked. That test now showed `[second-path]` faults first.
  - Closed the file: `5 passed`.

**PORT_M**
- Seed 1: exit 4. The same line as PORT_H, but it ends after `subprocess.py:1127)`. It gives no remedy. I stopped the process in a `discard`: `5 passed`, server ended.
- Seed 2: exit 4. `the build of its inputs gave DeprecationWarning: … Use … now(datetime.UTC). (tests/activesoup/test_forms.py:151)`. I made that change: `5 passed`.
- Seed 3: exit 4, 5 blocked. `the undo of its stocks gave ResourceWarning: unclosed file … (tests/activesoup/test_forms.py:134)`. I closed the file: `5 passed`.

**PORT_T**
- Seed 1: exit 4. `[unexpected-warning] line 152 of fileserver gave ResourceWarning: subprocess 2879404 is still running (/home/…/subprocess.py:1127), and a fixture expects a warning by a warns of its own`. Line 152 is the `subprocess.Popen(` call.
  - Followed the tail (a `warns` in the fixture): `5 passed`, exit 0, **and the server was still alive**. The second run hid the fault.
  - Followed the cause: `5 passed`, server ended.
- Seed 2: exit 4. `line 151 of timestamp gave DeprecationWarning: … Use … now(datetime.UTC). (tests/activesoup/test_forms.py:151), and a fixture expects a warning by a warns of its own`.
  - Followed Python's text: `5 passed`.
  - Followed the tail: also `5 passed`, with the deprecated call still there.
- Seed 3: exit 4, 5 blocked. `line 146 of localwebserver.discard gave ResourceWarning: unclosed file … (tests/activesoup/test_forms.py:134), and a fixture expects a warning by a warns of its own`. Line 146 is `value.stop()`, line 134 is the `open`.
  - Closed the file: `5 passed`.
  - Followed the tail: `5 passed`, exit 0, and the file still leaks. Only Python's own warning block still shows it.

## 3. Strong and weak points

**ORIGINAL_pytest**
- Strong: on seed 2 it gives the test, file, line, source line and replacement in one block.
- Weak: it says nothing at all on seeds 1 and 3. A tester learns nothing from either run.
- The runner can see both faults: with `-W always::ResourceWarning` it printed `subprocess … is still running`, and `conftest.py:126 … unclosed file` with the source line. Nothing in the default report says so, so this did not change the score.

**PORT_F**
- Strong: it shows the live process on seed 1 without an option, under the right test.
- Weak: a warning never carries a file, a line or a fixture. On seed 2 the tester must search for `utcnow`.
- Weak: it is silent on seed 3.
- Weak: its own `fork()` warning sits beside the seeded one in each run.

**PORT_H**
- Strong: it separates "the build of its inputs" from "the undo of its stocks", and gives the right line on seeds 2 and 3.
- Weak: the tail `a test expects a warning by warns` points at the wrong place. The warning comes before or after the test's body, so a `warns` in the test cannot catch it. I tried it on all three seeds; it failed each time and added unrelated faults.
- Weak: on seed 1 it names no fixture. The test has two inputs, and both start a process.

**PORT_M**
- Strong: the same facts as PORT_H with no wrong instruction. On seed 2 the line ends with the replacement and the exact place.
- Weak: on seed 1 the only location is `subprocess.py:1127`, and it does not say which of the two inputs is at fault.
- Weak: on seeds 1 and 3 it does not say what to change; the tester infers it from Python's text.

**PORT_T**
- Strong: the only version that names the fixture and its line on seed 1 (`line 152 of fileserver`), where the Python location is useless.
- Strong: on seed 3 it names the step (`localwebserver.discard`) and the leaking line.
- Weak: the tail names a remedy that works, but on seeds 1 and 3 it silences a real leak: green, exit 0, server alive or file unclosed.
- Weak: on seed 3 the first line number (146) is the call and not the line to change; on seed 2 line 151 is given twice.

PORT_H and PORT_M differ only in the tail. I took one point off PORT_H for it on each seed, because the only instruction that the runner itself adds failed when I followed it. A reader who takes the tail as a statement of a rule, not as advice, would score the two the same.

## 4. Bugs and rough edges (not scored)

- **All three purba ports miss a live server once the `Popen` object is kept.** With the object in a module list and still no stop, each gave `5 passed`, exit 0, server alive. `NOTES.md` mentions a `[process-left-alive]` error, but it did not appear here.
- PORT_F with the same half-fix printed the `ResourceWarning` after the report, with no test name, exit 0.
- purba: a `with warns(…)` that catches nothing is reported as six `[second-path] line N did not run` faults. No line says that the expected warning never came.
- purba, seed 3: the server is a per-case stock, so one leak gives five near-identical lines. Python's raw warning block also precedes each, and is printed even when a `warns` expects the warning.
- purba prints a `⚠ … reads the private name _raw_response` line under each case, also under a blocked one.
- purba: `path(tests/activesoup)` is refused; a file must be named. The refusal does name the file.
- purba: I ran the printed `purba @.purba/failed.q` on PORT_H seed 2 only. It works and runs only the blocked case.
- oxitest counts a passed test that has a warning outside `passed`: 5 tests show as `3 passed · 2 warnings`.

## Not checked

- `TMPDIR` pointed into `_review/tmp` in every run, so the log's path in the quotes is mine.
- I tried the "`warns` in the test" change on seed 3 in PORT_H only.
- I ended each server on 62124 before the next run. No server is alive now.
- The seeded copies, run outputs and scripts are in `/tmp/eval-soup-w7/blind/rater3/_review/`.
