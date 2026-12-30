Every seed ran in a fresh copy of each version, with only the activesoup file selected. Seeds 1 and 2 give their fixture to `test_can_submit_form_without_explicit_method`. All 15 seeded runs were repeated: the second run printed the same as the first, apart from pids and times.

## 1. Scores: criterion 8, what the line tells

| Version | Seed 1: server never stopped | Seed 2: deprecated call | Seed 3: file left open in clean-up |
|---|---|---|---|
| ORIGINAL_pytest | 1 | 5 | 1 |
| PORT_M | 2 | 3 | 1 |
| PORT_R | 3 | 5 | 4 |
| PORT_T | 4 | 5 | 4 |
| PORT_W | 2 | 4 | 3 |

No cell is "no fault": the server on 60124 was alive after every seed 1 run, and no version's seed 3 code closes the file. ORIGINAL_pytest and PORT_M do not report it.

## 2. Evidence

"Real repair" means: seed 1, stop the server after the test; seed 2, `datetime.now(datetime.UTC)`; seed 3, open the file in a `with`.

**ORIGINAL_pytest**
- Seed 1: `5 passed in 1.10s`, exit 0. It told me nothing, so there was nothing to follow.
- Seed 2: `…::test_can_submit_form_without_explicit_method` / `…/conftest.py:138: DeprecationWarning: datetime.datetime.utcnow() is deprecated … Use … datetime.datetime.now(datetime.UTC).` / `return datetime.datetime.utcnow().isoformat()`, exit 0. It gives test, file, line, source text and replacement. Real repair: the warning went away.
- Seed 3: `5 passed in 1.10s`, exit 0. Nothing told, nothing to follow.

**PORT_M**
- Seed 1: `test_can_submit_form_without_explicit_method │ ResourceWarning: subprocess 2887986 is still running`, `3 passed · 2 warnings`, exit 0. It gives fault and test, but no fixture, file or line. Real repair (`ctx.addfinalizer`): that warning went away and no server was left.
- Seed 2: same box, `DeprecationWarning: datetime.datetime.utcnow() is deprecated … Use … datetime.datetime.now(datetime.UTC).`, exit 0. It gives test and replacement, but no fixture, file or line. Real repair: that warning went away.
- Seed 3: `4 passed · 1 warning`, exit 0. The one warning is the `fork()` warning that the unseeded port also prints. Nothing told, nothing to follow.

**PORT_R**
- Seed 1: `…explicit_method project error: [unexpected-warning] the build of its inputs gave ResourceWarning: subprocess 2886833 is still running (…/lib/python3.12/subprocess.py:1127)`, exit 4. It gives fault, test and phase. The only location is in the standard library. Real repair (a stock with `discard`): 5 passed, exit 0, no server left.
- Seed 2: `the build of its inputs gave DeprecationWarning: … Use … datetime.datetime.now(datetime.UTC). (tests/activesoup/test_forms.py:136)`, exit 4. Line 136 is the faulty line. Real repair: 5 passed, exit 0.
- Seed 3: `the undo of its stocks gave ResourceWarning: unclosed file <… name='…/localwebserver.log' mode='w' …> (tests/activesoup/test_forms.py:133)`, on all 5 tests, `5 blocked`, exit 4. Line 133 is the faulty line. Real repair: 5 passed, exit 0.

**PORT_T**
- Seed 1: `line 137 of fileserver gave ResourceWarning: subprocess 2886983 is still running (…/subprocess.py:1127), and a fixture expects a warning by a warns of its own`, exit 4. Line 137 is the `Popen` line. Followed literally (`with warns(ResourceWarning, …)` in the fixture): 5 passed, exit 0, **server still alive**. Real repair: 5 passed, no server left.
- Seed 2: `line 136 of started_at gave DeprecationWarning: … (tests/activesoup/test_forms.py:136), and a fixture expects a warning by a warns of its own`, exit 4. Real repair: 5 passed. The literal `warns` also passed, with the deprecated call still there.
- Seed 3: `line 145 of localwebserver.discard gave ResourceWarning: unclosed file <…localwebserver.log…> (tests/activesoup/test_forms.py:133), and a fixture expects …`, on all 5 tests, exit 4. Real repair: 5 passed. The literal `warns` in `discard`: 5 passed, exit 0, the code still never closes the file, and Python's own warning text still printed above each `passed` line.

**PORT_W**
- Seed 1: PORT_R's line plus `, and a test expects a warning by warns`, exit 4. Followed literally (`warns` in the test): still blocked, exit 4, the same fault, plus three new ones: `[second-path] line 190 did not run …`, and the same for 191 and 192. Real repair: 5 passed, no server left.
- Seed 2: PORT_R's line, with `(tests/activesoup/test_forms.py:136)`, plus the same ending, exit 4. Literal `warns` in the test: still blocked, plus three `[second-path]` faults. Real repair: 5 passed.
- Seed 3: PORT_R's line, with `test_forms.py:133`, plus the same ending, on all 5 tests, exit 4. Literal `warns` in one test: all 5 still blocked, and that test gained three `[second-path]` faults. Real repair: 5 passed.

## 3. Strong and weak points

**ORIGINAL_pytest**
- Strong: seed 2 is complete. It is the only report that puts the source line inside the warning entry itself.
- Weak: it is silent on seeds 1 and 3. `5 passed`, exit 0, on the first run and the second.
- Weak: seed 1 shows only if the old server is left alive. The next run then prints a raw `OSError: [Errno 98] Address already in use` traceback that names no test or fixture, and still exits 0.

**PORT_M**
- Strong: it reports the running subprocess under the right test, where the original says nothing.
- Weak: no warning has a file, line or fixture name. In seed 2 a tester has to search for `utcnow`.
- Weak: seed 3 is silent. It stayed silent when I gave the fixture `lifetime="function"`, so the `package` lifetime is not the cause.
- Weak: its constant `fork()` warning sits beside the real one, and the exit code stays 0.

**PORT_R**
- Strong: seeds 2 and 3 end in the exact file and line, and nothing in the line misleads.
- Strong: "the build of its inputs" and "the undo of its stocks" say which phase to look in.
- Weak: it never names the fixture. In seed 1 the test has two inputs, and the only location is `subprocess.py:1127`.
- Weak: seed 3 repeats one fault for 5 tests, and does not say "close it".

**PORT_T**
- Strong: it names the fixture and its line every time: `line 137 of fileserver`, `line 136 of started_at`, `line 145 of localwebserver.discard`. It is the only version that leads to the right line in seed 1.
- Weak: its only advice is to expect the warning. In seed 1 that turned the run green with the server still alive. It never says to stop the process or close the file.
- Weak: in seed 3 the line leads with 145, the call; the line to change, 133, comes later in brackets. The fault is also repeated 5 times.

**PORT_W**
- Strong: it has the same exact file and line as PORT_R in seeds 2 and 3.
- Weak: its ending is wrong for all three seeds. The warning comes from a fixture, and a `warns` in the test cannot catch it. Following it never cleared the fault, and added three more each time.
- Weak: it does not name the fixture. In seed 1 the reader gets a standard-library line and advice that fails.

## 4. Bugs and rough edges (not scored)

- **Three `purba` versions, seed 1:** keeping the `Popen` in a module list, still with no stop, gives 5 passed and exit 0 with the server alive. They catch the lost object, not the lost server. The ports' notes mention a `[process-left-alive]` error; it did not appear here.
- **Three `purba` versions, seed 3:** Python's raw three-line warning also prints above each report line, so one fault takes 20 lines.
- **Three `purba` versions:** a fault in the test's own fixture is counted as `1 blocked; 1 project error`. `FORM.md` describes "blocked" mostly as waiting on another case.
- **Three `purba` versions:** `FORM.md` says `tempfile` points into a directory for each case. In the clean-up step, the log file landed directly in the run's `TMPDIR`.
- **PORT_M:** the count line leaves out tests that warned: `3 passed · 2 warnings` for 5 passing tests.
- **PORT_M:** `@oxi.fixture` with no `lifetime` gives `TypeError: fixture() takes 0 positional arguments but 1 was given`, with no file or line.
- **ORIGINAL_pytest:** with `-W default` added, it reports both silent seeds. Seed 3 then names `conftest.py:125`; seed 1 names only `subprocess.py:1127`. I scored the command in `RUN.md`, without that flag.

Not checked: other placements of the seeds, and the versions' other flags. Limits: I set `TMPDIR` to a folder under `_review/`, so the seed 3 log stayed there. No server is left on 60123 or 60124.
