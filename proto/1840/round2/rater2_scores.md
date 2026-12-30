**Setup.** Every seed ran twice in its own copy, and again after I followed the report. The seeded test is `test_unspecified_fields_can_be_suppressed_on_form_submission` ("test_unspecified…" below). All four versions pass unseeded. The seeds are real faults in every version, so there is no "no fault" cell. PORT_R and PORT_W have identical test files; their lines differ only by a last clause that PORT_W adds.

## 1. Scores, criterion 8

| Version | Seed 1 (server left) | Seed 2 (deprecated call) | Seed 3 (leak in clean-up) | Seed 4 (warning on purpose) |
|---|---|---|---|---|
| ORIGINAL_pytest | 2 | 5 | 1 | 3 |
| PORT_F | 3 | 4 | 1 | 2 |
| PORT_R | 4 | 5 | 5 | 3 |
| PORT_W | 3 | 4 | 4 | 4 |

How I took points off: a missing or half-given place to change, a remedy that is only implied or absent, and advice that hides the fault, each cost a point. A silent run gets 1.

## 2. Evidence per seed

**ORIGINAL_pytest**
- Seed 1: exit 0, `5 passed`, no line about the server, which stayed alive on 61124. Run 2, with that server alive: still `5 passed`, exit 0, but a raw traceback from `http/server.py` appears, `OSError: [Errno 98] Address already in use`. It names no port, test or fixture. It showed in all 6 runs with a server alive. Run 1 gave nothing to follow. I added a `yield` and a stop: the server is gone, and the report is the same as run 1's.
- Seed 2: exit 0. `conftest.py:146: DeprecationWarning: datetime.datetime.utcnow() is deprecated … Use … datetime.datetime.now(datetime.UTC)`, under the test's id, with the source line printed. Followed: the warning went.
- Seed 3: exit 0, `5 passed`, same as the unseeded run, both times. The leak is real: with `PYTHONWARNINGS=default`, pytest names `conftest.py:125`. Nothing to follow.
- Seed 4: exit 0. `conftest.py:151: DeprecationWarning: old_name is deprecated, use new_name`, then `return old_name()` and a link to the "capture-warnings" docs. The only advice in the text, `use new_name`, removes the call, so it does not count. I wrapped the call in `pytest.warns` from my own knowledge: the warning went.

**PORT_F**
- Seed 1: exit 0. `┌─ test_unspecified… │ ResourceWarning: subprocess 3319798 is still running`. It gives the fault and the test, but no fixture, file or line. Run 2: the same, plus the raw `Address already in use` traceback. Followed (stop through `ctx.addfinalizer`): the warning and the server went.
- Seed 2: exit 0. The same box, with Python's full text (`utcnow() is deprecated … Use … now(datetime.UTC)`). It gives the call and its replacement, but no file, line or fixture. Followed: the warning went.
- Seed 3: exit 0, `4 passed · 1 warning`, same as the unseeded run, both times. With `PYTHONWARNINGS=default`, Python names `server.py:114`, so the leak is real and the report drops it.
- Seed 4: exit 0. `│ DeprecationWarning: old_name is deprecated, use new_name`. Test only: no place, and no way to say "on purpose". I used `oxi.warns` in the fixture from the package's docstring: the warning went.

**PORT_R**
- Seed 1: exit 4. `…::test_unspecified… project error: [unexpected-warning] line 153 of file_server gave ResourceWarning: subprocess 3308566 is still running (…/lib/python3.12/subprocess.py:1127)`. Line 153 is the `Popen` line. The path in brackets is the standard library's, and the remedy is only implied. Run 2: the same line, plus the raw traceback. Followed (a `Samples` stock that stops it in `discard`): 5 passed, exit 0, server gone.
- Seed 2: exit 4. `line 151 of stamp gave DeprecationWarning: … Use … now(datetime.UTC). (tests/activesoup/test_forms.py:151)`. Test, fixture, file, line and replacement in one line. Followed: 5 passed, exit 0.
- Seed 3: exit 4, `5 blocked`. `line 145 of localwebserver.discard gave ResourceWarning: unclosed file <… name='…/stopped.log' …> (tests/activesoup/test_forms.py:133)`. Line 145 calls `stop`, line 133 is the `open`. Python's own warning above it prints the source line. Followed (`with open`): 5 passed, exit 0.
- Seed 4: exit 4. `line 155 of old_value gave DeprecationWarning: old_name is deprecated, use new_name (tests/activesoup/test_forms.py:155)`. The place is exact. Only the tag `[unexpected-warning]` hints that a warning can be expected. My first guess, `warns` in the test, gave the same line again, exit 4. `warns` in the fixture passed, exit 0.

**PORT_W** (each line is PORT_R's, plus `, and a fixture expects a warning by a warns of its own`)
- Seed 1: exit 4. PORT_R's line plus the clause. Stopping the server: 5 passed. Following the clause (`with warns(ResourceWarning, …)` around `Popen`): 5 passed, exit 0, **and the server stayed alive**. The next run passed too, with only the raw traceback.
- Seed 2: exit 4. PORT_R's line plus the clause. `now(datetime.UTC)`: passed. Following the clause also passed, with `utcnow()` still in place.
- Seed 3: exit 4, `5 blocked`. PORT_R's line plus the clause. `with open`: passed. Following the clause in `stop` also passed, with the file still never closed.
- Seed 4: exit 4. `line 155 of old_value gave DeprecationWarning: … (…test_forms.py:155), and a fixture expects a warning by a warns of its own`. I followed it: `warns` in the fixture passed at once, exit 0, with the call and its warning kept.

## 3. Strong and weak points

**ORIGINAL_pytest**
- Strong: for a deprecation it gives the test id, file, line, source line and Python's replacement (seeds 2 and 4).
- Weak: it is silent on both resource faults; seed 3 is the same as a clean run, twice.
- Weak: seed 1 shows only on a second run, as a traceback that nothing ties to a test or fixture.
- Weak: on seed 4 the only remedy is a docs link.

**PORT_F**
- Strong: it reports the live subprocess on the first run and names the test.
- Weak: no warning has a file, line or fixture (seeds 1, 2 and 4); the tester must search from the test to the fixture.
- Weak: the clean-up's leak never reaches the report (seed 3).
- Weak: every run, seeded or not, also carries a `fork()` DeprecationWarning, so a real one is one of two.

**PORT_R**
- Strong: one line gives the test, the fixture and its line on all four seeds, and it blocks the test (exit 4).
- Strong: it is one of two versions that see seed 3, and it names both the clean-up step and the leaking line.
- Weak: on seed 1 the only file path points into `subprocess.py`.
- Weak: on seed 4 it does not say how to accept the warning, and the natural wrong guess gives the same line with no new hint.

**PORT_W**
- Strong: the same exact places as PORT_R on all four seeds.
- Strong: on seed 4 it names the construct and where it goes; it worked at the first try.
- Weak: the same clause ends the line on seeds 1 to 3, where following it turns the run green and keeps the fault. Seed 1 is the worst: the server stays alive.
- Weak: the clause reads as a statement about the fixture ("a fixture expects…"), not as something to do. That is why seed 4 is not a 5.

## 4. Rough edges (not scored)
- PORT_R and PORT_W see the server only because the `Popen` object is dropped. With it kept in a module list, both gave 5 passed, exit 0, with the server alive. PORT_F then put the warning after its report, with no test named.
- PORT_F: the same `stamp` fixture taken as a `Fixture[str]` parameter, not through `fx`, gave no warning at all. This confirms its NOTES.
- PORT_F: `@oxi.fixture` without brackets ends the run with `TypeError: fixture() takes 0 positional arguments but 1 was given`, with no file or line, exit 3.
- PORT_F: a test with a warning leaves the "passed" count (`3 passed · 2 warnings` for 5 tests).
- PORT_R and PORT_W: seed 3 prints each leak twice, for each of five tests, among the Flask logs.
- PORT_R and PORT_W: the leaked log went to the run's `TMPDIR`, though FORM.md says that each case has a temporary directory of its own.
- PORT_R and PORT_W: `purba --help` gives `invocation error: --help names no test; the nearest is tests`.

**Not checked:** the pytest docs page behind the link (no web). I ran only the activesoup file. No server of mine is left alive.
