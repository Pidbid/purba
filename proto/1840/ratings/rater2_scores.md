Criterion 8, "what the line tells", on tests/activesoup/test_forms.py. I ran each seed twice in a copy, and ended the left server between runs. In all 15 cells the second run gave the same report; only pids and times changed. In every version all three seeds are real faults, so no cell is "no fault".

1. TABLE

| Version | Seed 1: server never stopped | Seed 2: deprecated call | Seed 3: clean-up leaks a file |
|---|---|---|---|
| ORIGINAL_pytest | 1 | 5 | 1 |
| PORT_H | 4 | 5 | 4 |
| PORT_K | 3 | 4 | 4 |
| PORT_T | 2 | 3 | 3 |
| PORT_W | 2 | 3 | 1 |

"Fix" below means that I repaired the cause: stop the server, call `now(datetime.UTC)`, or close the file. All 15 fixes gave a clean report (5 tests pass, exit 0) and left no server alive. PORT_W keeps the one `fork()` warning that its unseeded run also has. "Literal" means that I did what the end of the line says. Only H and T have such an ending. The seeded test in seeds 1 and 2 is `test_can_submit_form_without_explicit_method`.

2. EVIDENCE

ORIGINAL_pytest
- Seed 1: `5 passed in 1.10s`, exit 0. It says nothing, while the server still listened on 61124. There is nothing to follow. After the fix the report is the same as before.
- Seed 2: `…::test_can_submit_form_without_explicit_method` / `…/conftest.py:146: DeprecationWarning: datetime.datetime.utcnow() is deprecated … Use … datetime.datetime.now(datetime.UTC).` / `return datetime.datetime.utcnow().isoformat()`, exit 0, `5 passed, 1 warning`. It gives the test, file, line, source text and replacement. Fix: the warning is gone.
- Seed 3: `5 passed in 1.10s`, exit 0. It says nothing. After the fix the report is the same.

PORT_H
- Seed 1: `…explicit_method project error: [unexpected-warning] line 152 of files_port gave ResourceWarning: subprocess 2886086 is still running (…/lib/python3.12/subprocess.py:1127), and a fixture expects a warning by a warns of its own`, exit 4. It gives the test, the fixture and the exact `Popen` line. Fix: clean. Literal (`with warns(ResourceWarning, …)` round the `Popen`): `5 cases: 5 passed`, exit 0, and the server was still alive.
- Seed 2: `line 151 of started_at gave DeprecationWarning: … Use … datetime.datetime.now(datetime.UTC). (tests/activesoup/test_forms.py:151), and a fixture expects a warning by a warns of its own`, exit 4. Fix: clean. Literal: also passes, but keeps the deprecated call.
- Seed 3: `line 146 of localwebserver.discard gave ResourceWarning: unclosed file <… name='…/server.log' …> (tests/activesoup/test_forms.py:134), and a fixture expects …`, five times, `5 blocked`, exit 4. It gives the stop step, the leaking line and the file. Fix: clean. Literal: 5 passed, exit 0, and the leak stays.

PORT_K
- Seed 1: `…explicit_method project error: [unexpected-warning] the build of its inputs gave ResourceWarning: subprocess 2886398 is still running (…/lib/python3.12/subprocess.py:1127)`, exit 4. It gives the test and the cause, but no fixture; the only line is in the standard library. The test has two inputs, and both start a process. There is no advice. Fix: clean.
- Seed 2: `the build of its inputs gave DeprecationWarning: … Use … datetime.datetime.now(datetime.UTC). (tests/activesoup/test_forms.py:151)`, exit 4. The line is exact, and the fixture has no name. Fix: clean.
- Seed 3: `the undo of its stocks gave ResourceWarning: unclosed file <… name='…/server.log' …> (tests/activesoup/test_forms.py:134)`, five times, exit 4. It gives the exact leaking line. Fix: clean.

PORT_T
- Seed 1: K's line plus `, and a test expects a warning by warns`, exit 4. Fix: clean. Literal (`warns` in the test): still exit 4 with the same error, plus six `[second-path] line 188 did not run…` errors.
- Seed 2: K's line plus the same ending, exit 4. Fix: clean. Literal: still exit 4, with the same error and six `[second-path]` errors.
- Seed 3: K's line plus the same ending, five times, exit 4. Fix: clean. Literal, tried in one test: that test still has the error, plus six more.

PORT_W
- Seed 1: `┌─ test_can_submit_form_without_explicit_method │ ResourceWarning: subprocess 2911652 is still running`, `3 passed · 2 warnings`, exit 0. It gives the test and the cause, but no fixture, file or line. Fix: that warning is gone.
- Seed 2: the same box with `DeprecationWarning: datetime.datetime.utcnow() is deprecated … Use … datetime.datetime.now(datetime.UTC).`, exit 0. It gives the test and the replacement, but no place. Fix: that warning is gone.
- Seed 3: `4 passed · 1 warning`, exit 0, the same as the unseeded run. It says nothing about the file. After the fix the report is the same.

3. STRONG AND WEAK POINTS

ORIGINAL_pytest
- Strong: seed 2 is complete: test, `conftest.py:146`, the source line, and the call to use instead.
- Weak: it is silent on both resource faults. Seeds 1 and 3 print the same report as a healthy run.
- Weak: a second run adds nothing, so a tester has no reason to look.

PORT_H
- Strong: it is the only version that names the fixture: `files_port`, `started_at`, `localwebserver.discard`.
- Strong: in seed 1 it is the only one that points at a line of the tester's file (152). In seed 3 it gives both the calling line (146) and the leaking line (134).
- Weak: its only advice of its own is to expect the warning. In seeds 1 and 3 that hides the fault: the run is green while the server lives or the file leaks. It never says "stop the process" or "close the file". This costs it a point in seeds 1 and 3. In seed 2 Python's own text gives the right repair first.

PORT_K
- Strong: when the warning starts in the tester's file, the place is exact (`test_forms.py:151`, `:134`).
- Strong: it adds no advice, so nothing misleads.
- Weak: "the build of its inputs" and "the undo of its stocks" do not say which input or stock. In seed 1 this matters, because `subprocess.py:1127` is no line that a tester can change.

PORT_T
- Strong: it has the same facts and exact lines as K.
- Weak: its ending sends the tester to the wrong place. A `warns` in the test cannot catch a warning from a fixture's build or undo, and following it gave more errors in all three seeds.
- Weak: in seed 1 the line has no usable place, so that wrong advice is the only thing to act on.

PORT_W
- Strong: short boxes, each under the name of its test. Seed 2 keeps Python's replacement text.
- Weak: no warning has a file, a line or a fixture, also with `-vv`.
- Weak: seed 3 is silent. The clean-up runs after the last test, and its warning is not reported.
- Weak: each run already has one unrelated `fork()` warning, so a real one is easier to miss.

4. BUGS AND ROUGH EDGES (not scored)
- purba (H, K, T): server logs and prints of passing cases appear in the report, though FORM.md says output "is shown only when it fails".
- purba, seed 3: Python's own warning block, with the source line, also appears above each error. It comes from a second `stop` through `atexit`: without the `atexit.register` line the block is gone and the errors stay. I gave no credit for it.
- purba: FORM.md says `tempfile` points into a directory for each case. In seed 3 `tempfile.gettempdir()` gave the run's own `TMPDIR`, and `server.log` stayed there.
- purba: the report ends with `rerun 1 blocked: purba @.purba/failed.q`. In seed 1 that command works and prints the same error. The count says `1 blocked; 1 project error` for one fault.
- PORT_T, after the literal advice: nothing says that `warns` saw no warning. The `[second-path]` lines hide that.
- oxitest: `@oxi.fixture` without `lifetime=` stops the run, exit 3, with only `TypeError: fixture() takes 0 positional arguments but 1 was given`: no file and no line. My first seeds for PORT_W hit this; I corrected them and ran them again.

Limits: "literal" is my reading of the ending of the H and T lines. I ran only the activesoup file. No server from my runs is left alive.
