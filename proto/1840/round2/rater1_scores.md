# Criterion 8, "What the line tells", activesoup file

The reports split on two points: whether the fault shows at all, and whether the line says where it is and what to do. pytest says nothing on the two leaks (seeds 1 and 3). oxitest (PORT_W) says nothing on seed 3, and never names a fixture or line. PORT_K and PORT_Q name test, fixture and line each time. They differ only in Q's extra tail, ", and a fixture expects a warning by a warns of its own". That tail is the answer on seed 4 and a wrong lead on seeds 1 to 3.

## 1. Scores

| Version | Seed 1 | Seed 2 | Seed 3 | Seed 4 |
|---|---|---|---|---|
| ORIGINAL_pytest | 1 | 5 | 1 | 4 |
| PORT_K | 4 | 5 | 5 | 3 |
| PORT_Q | 3 | 4 | 4 | 5 |
| PORT_W | 3 | 4 | 1 | 2 |

Every version has a counterpart of every seed, and no cell is "no fault".
My scale: 5 = the report gives what went wrong, the test, the fixture or line, and what to change. I took off a point for each one missing, and for a lead to a wrong repair. 1 = silent. pytest got a point back on seed 4 for its docs link.

## 2. Evidence

The seeded test is always `test_unspecified_fields_can_be_suppressed_on_form_submission`. I checked that each quoted line number is right. A second run of each unchanged seed gave the same lines, except where noted.

**ORIGINAL_pytest**
- Seed 1: `5 passed in 1.12s`, exit 0, server still alive. It told nothing, so there was nothing to follow. A run with the first server still alive adds a stray `OSError: [Errno 98] Address already in use` traceback that names no test or fixture, still exit 0. With the server stopped properly, the report is still `5 passed`.
- Seed 2: `conftest.py:138: DeprecationWarning: datetime.datetime.utcnow() is deprecated … Use … datetime.datetime.now(datetime.UTC)`, then the source line, under the test's id. Exit 0. Followed: the warning went.
- Seed 3: `5 passed`, exit 0. Silent. Same report after the file is closed.
- Seed 4: `conftest.py:143: DeprecationWarning: old_name is deprecated, use new_name` / `return old_name()`, plus `Docs: …/capture-warnings.html`. Exit 0. It gives the place; only the link leads to how to expect a warning. `pytest.warns` in the fixture: the warning went.

**PORT_K**
- Seed 1: `project error: [unexpected-warning] line 137 of fileserver gave ResourceWarning: subprocess 3309038 is still running (…/python3.12/subprocess.py:1127)`. Exit 4. Test, fixture and line; "stop it" is only implied, and the path in brackets is the standard library. Made it a stock that terminates and waits: `5 passed`, exit 0, no server left.
- Seed 2: `line 136 of started_at gave DeprecationWarning: … Use … datetime.datetime.now(datetime.UTC). (tests/activesoup/test_forms.py:136)`. Exit 4. Followed: `5 passed`, exit 0.
- Seed 3: `line 146 of localwebserver.discard gave ResourceWarning: unclosed file <… name='/tmp/localwebserver.log' mode='w' …> (tests/activesoup/test_forms.py:134)`. Exit 4. It names the calling line, the line that opens the file, and the file. All 5 tests are blocked with the same line. Closed the file: `5 passed`, exit 0.
- Seed 4: `line 140 of old_number gave DeprecationWarning: old_name is deprecated, use new_name (…:140)`. Exit 4. The only advice is "use new_name", the repair that does not count. Nothing says that a warning can be expected. I put `warns` in the test first: the same line came back, with no hint why. `warns` in the fixture: `5 passed`, exit 0.

**PORT_Q** (same lines as K, plus the tail)
- Seed 1: `… subprocess 3311301 is still running (…subprocess.py:1127), and a fixture expects a warning by a warns of its own`. Exit 4. Followed the tail (`with warns(ResourceWarning, match="still running")` round the `Popen`): `5 passed`, exit 0, and the server was still alive. The real repair (a stock) also gives `5 passed`, with no server left.
- Seed 2: K's line plus the tail. Exit 4. Python's own advice: `5 passed`. The tail: also `5 passed`, with `utcnow()` still there.
- Seed 3: K's line plus the tail, 5 times. Exit 4. Closed the file: `5 passed`. The tail, in `discard`: also `5 passed`, exit 0, file still not closed (Python's raw `unclosed file` text stays on the terminal).
- Seed 4: `line 140 of old_number gave DeprecationWarning: old_name is deprecated, use new_name (…:140), and a fixture expects a warning by a warns of its own`. Exit 4. It names the tool and the place. Followed: `5 passed`, exit 0, the call and its warning kept. With `warns` wrongly in the test, the repeated line still says where it belongs.

**PORT_W**
- Seed 1: under the test's name, `ResourceWarning: subprocess 3319840 is still running`. Exit 0, server still alive. No fixture, file or line. The pid is the live server's, so `ps` finds it. Kept the `Popen` and added finalizers: the warning went, no server left.
- Seed 2: under the test's name, `DeprecationWarning: datetime.datetime.utcnow() is deprecated … Use … datetime.datetime.now(datetime.UTC).` Exit 0. The repair is clear, but not that the call sits in `__fixtures__.py`. Followed: the warning went.
- Seed 3: only the usual `fork()` warning. Exit 0. Silent. Same report after the file is closed.
- Seed 4: under the test's name, `DeprecationWarning: old_name is deprecated, use new_name`. Exit 0. No place, no word on expecting it, and the only advice is the repair that does not count. `oxi.warns` in the fixture: the warning went.

## 3. Strong and weak points

**ORIGINAL_pytest**
- Strong: a deprecation comes with path, line, source text and test id (seeds 2, 4).
- Strong: a docs link on how to handle warnings.
- Weak: nothing on either leak; faulty and repaired runs print the same (seeds 1, 3).
- Weak: the fixture is not named; you get it from the file and line.

**PORT_K**
- Strong: test, fixture and line in one sentence, on all four seeds.
- Strong: on seed 3 it gives both `localwebserver.discard` and the line that opened the file.
- Strong: exit 4, so no seed goes unseen.
- Weak: it blocks the case on seed 4 but never says how to accept a wanted warning; a wrong try gets the identical line.
- Weak: on seed 1 the bracketed path is Python's `subprocess.py`, not the tester's file.

**PORT_Q**
- Strong: everything K's line gives.
- Strong: on seed 4 the line alone is enough to make the right repair, also after a wrong first try.
- Weak: the tail is the same for every warning. On seeds 1 to 3, following it makes the run green with the fault still there.
- Weak: "a warns of its own" is hard to read if you do not know `warns`.

**PORT_W**
- Strong: it catches the live subprocess that pytest misses (seed 1), with a usable pid.
- Strong: short, and tied to a test.
- Weak: no fixture, file or line for any warning, so a fault in a fixture looks like the test's.
- Weak: silent on the clean-up leak (seed 3).
- Weak: an unrelated `fork()` warning in every run sits beside the real one.

## 4. Bugs and rough edges (not scored)

- K and Q: keep the `Popen` in a module list, still without stopping it, and the run gives `5 passed`, exit 0, with the server alive. The seed 1 line comes from Python's warning about the dropped object, not from a check for live processes.
- K and Q: `FORM.md` says each case has its own temporary directory. `tempfile.gettempdir()` gave the shared one in `sample` and `discard` (printed in K; Q's seed 3 path was also `/tmp/localwebserver.log`).
- K and Q: `FORM.md` says `warns(T)` by type alone is refused. In a fixture it passed.
- PORT_W: a fixture taken as a `Fixture[str]` parameter loses its warning: seed 2 that way prints nothing. `NOTES.md` says so, and I confirmed it. I scored the port's own `fx` way.
- PORT_W: `3 passed · 2 warnings` for five passing tests reads as if two did not pass.
- PORT_W: `@oxi.fixture` without `lifetime=` gives a `TypeError` with no file or line. That was my mistake in writing the seed; I corrected it before scoring.

Not checked: other flags or verbosity levels, and the loguru file in any version. All servers that my runs left alive were ended.
