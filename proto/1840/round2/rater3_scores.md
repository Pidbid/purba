1. SCORES, criterion 8 "what the line tells" (1-5, 5 = best)

| Version         | Seed 1: server not stopped | Seed 2: utcnow() | Seed 3: clean-up leaks a file | Seed 4: warning on purpose |
|-----------------|---|---|---|---|
| ORIGINAL_pytest | 1 | 5 | 1 | 4 |
| PORT_D          | 4 | 5 | 4 | 3 |
| PORT_Q          | 3 | 4 | 3 | 4 |
| PORT_R          | 2 | 3 | 1 | 2 |

No cell is "no fault": each seed has a counterpart in each version. Only the activesoup file was run. The seeded fixture is an input of `test_unspecified_fields_can_be_suppressed_on_form_submission` ("test 2"). Seed 3 is in `LocalWebServer.stop`. In PORT_R the fixture is read through `fx`, as that port does. Unseeded, all four run 5 tests and exit 0.

2. EVIDENCE PER SEED

ORIGINAL_pytest
- Seed 1: `5 passed in 1.10s`, exit 0, no other line. The server was still alive after the run. The report gives nothing to follow. (Probe: `-W default` does show the ResourceWarning, but at `subprocess.py:1127`.)
- Seed 2: `…::test_unspecified_fields… / …/conftest.py:146: DeprecationWarning: datetime.datetime.utcnow() is deprecated … Use … datetime.datetime.now(datetime.UTC).`, then the source line. Exit 0, `5 passed, 1 warning`. Followed: the warning went, `5 passed`.
- Seed 3: `5 passed in 1.10s`, exit 0, nothing about the file. Nothing to follow. (Probe: `-W default` names `conftest.py:125`, `unclosed file`, and the source line.)
- Seed 4: `…/conftest.py:151: DeprecationWarning: old_name is deprecated, use new_name / return old_name()`, and `-- Docs: …/capture-warnings.html`. Exit 0. "use new_name" does not count here. The line itself does not say how to expect a warning; the link's title points that way (I did not open it). With `pytest.warns(DeprecationWarning, match=…)` in the fixture, the warning went from the report.

PORT_D
- Seed 1: `…test 2 project error: [unexpected-warning] line 152 of otherserver gave ResourceWarning: subprocess 3313633 is still running (/home/…/subprocess.py:1127)`. Exit 4. Line 152 is the Popen line. It names test, fixture, line and fault, but not the repair, and the path in brackets is the standard library's. Followed (a stock whose `discard` ends the process): `5 passed`, exit 0, no server left.
- Seed 2: `[unexpected-warning] line 151 of stamp gave DeprecationWarning: …utcnow() is deprecated … Use … datetime.datetime.now(datetime.UTC). (tests/activesoup/test_forms.py:151)`. Exit 4. Followed: `5 passed`, exit 0.
- Seed 3: `[unexpected-warning] line 145 of localwebserver.discard gave ResourceWarning: unclosed file <… name='/tmp/lws-stop.log' …> (tests/activesoup/test_forms.py:133)`. Exit 4, `5 cases: 5 blocked; 5 project errors`. Line 145 is the call of `stop`, line 133 the `open`. Followed (`with open(…)`): `5 passed`, exit 0.
- Seed 4: `[unexpected-warning] line 155 of legacy gave DeprecationWarning: old_name is deprecated, use new_name (tests/activesoup/test_forms.py:155)`. Exit 4. The only advice is "use new_name", which does not count. `warns` around the call in the test gave the same line again, exit 4. `warns` inside the fixture gave `5 passed`, exit 0, but the report never says so.

PORT_Q: the same lines and exit codes as PORT_D, each ending in `, and a fixture expects a warning by a warns of its own`.
- Seed 1: exit 4. Stopping the server: `5 passed`, no server left. Following the added words instead (`with warns(ResourceWarning, match="still running")` in the fixture): `5 passed`, exit 0, and the server was still alive.
- Seed 2: exit 4. `now(datetime.UTC)`: `5 passed`. Following the added words: also `5 passed`, with the deprecated call still there.
- Seed 3: exit 4, five project errors. Closing the file: `5 passed`. Following the added words (`warns` around `value.stop()` in `discard`): `5 passed`, exit 0, and the file still leaks; only Python's raw ResourceWarning text stays above each `passed` line.
- Seed 4: exit 4. Following the added words (`with warns(DeprecationWarning, match="old_name is deprecated")` in `legacy`): `5 passed`, exit 0, with call and warning kept. With a wrong pattern: `the warns at line 155 expects DeprecationWarning matching 'zzz', and it warned 'old_name is deprecated, use new_name'`.

PORT_R
- Seed 1: `┌─ test_unspecified_fields… │ ResourceWarning: subprocess 3327869 is still running`. Exit 0, `3 passed · 2 warnings`. Names the test and the fault; no fixture, file, line or repair. Followed (`ctx.addfinalizer` with terminate and wait): the block went, no server left.
- Seed 2: `│ DeprecationWarning: datetime.datetime.utcnow() is deprecated … Use … datetime.datetime.now(datetime.UTC).` Exit 0. Gives test and repair; no fixture or line. Followed: the block went.
- Seed 3: exit 0, `4 passed · 1 warning`, the same as the unseeded run. That one warning is about `fork()`. The leaked file is not mentioned. Nothing to follow.
- Seed 4: `│ DeprecationWarning: old_name is deprecated, use new_name`. Exit 0. Names the test only, and its only advice does not count. `oxi.warns(…, match=…)` in the fixture removed the block; the report does not say so.

3. STRONG AND WEAK POINTS

ORIGINAL_pytest
- Strong: seeds 2 and 4 give test, file, line, the source text of the line, and the message.
- Strong: the docs link is the only pointer to more help on seed 4 outside PORT_Q.
- Weak: silent on both leaks. Seeds 1 and 3 print the same report as a clean run.
- Weak: it does not name the fixture; the source line makes up for it.

PORT_D
- Strong: all four seeds are reported, with exit 4, on the test that has the fault.
- Strong: it names the fixture and its line, also in the clean-up: `line 145 of localwebserver.discard … (…test_forms.py:133)`.
- Strong: nothing in the line points to a wrong repair on seeds 1 to 3.
- Weak: on seed 4 it blocks the test and gives no way to keep the warning. The natural first try, `warns` in the test, returns the same line.
- Weak: seed 1 does not say how a fixture stops what it started. Seed 3 repeats one fault five times.

PORT_Q
- Strong: the same facts as PORT_D on all four seeds.
- Strong: seed 4 is the only ported line that names the repair, and that repair worked. "of its own" also answers the wrong try in the test.
- Weak: the same words come on seeds 1 to 3, where they point to hiding the fault. On seed 1, following them gave `5 passed` with a server left alive.
- Weak: the wording reads as a statement about the file, not as an instruction, and shows no code. It also stands beside "use new_name".

PORT_R
- Strong: seed 1 is shown by default, under the right test. Seed 2 passes on Python's own advice.
- Weak: no fixture, file or line on any seed; the tester must search the fixtures by hand.
- Weak: seed 3 is lost entirely.
- Weak: a `fork()` warning that no seed caused stands in every run, beside the real one.
- Weak: a test with a warning drops out of the passed count (`3 passed · 2 warnings` for 5 tests that ran).

4. BUGS AND ROUGH EDGES (not scored)
- PORT_D and PORT_Q: with the `Popen` kept in a module global, the server stays alive and the run says `5 passed`, exit 0. So these runners catch seed 1 through Python's ResourceWarning, not through the live process.
- PORT_D and PORT_Q: `warnings.catch_warnings()` with `simplefilter("ignore")` in the fixture also gives `5 passed`. `with warns(DeprecationWarning):` with neither `match=` nor `as` passes in a fixture, though FORM.md says a type alone is refused.
- PORT_D and PORT_Q: in `discard`, the temporary directory was `/tmp`, not the case's own directory.
- PORT_D and PORT_Q: `purba @.purba/failed.q`, which the report prints, reran only the blocked test, as promised.
- PORT_R: when the test takes the fixture as a `Fixture[T]` parameter, the warnings of seeds 1 and 2 are lost: `4 passed · 1 warning`, the `fork()` one only. NOTES.md claims this; confirmed.
- PORT_R: a wrong fixture declaration gives `TypeError: fixture() missing 1 required keyword-only argument: 'lifetime'` with no file or line, exit 3. I hit this with my first seeds; the scores come from corrected ones.

LIMITS: most seeds and repairs ran only once. Seed 3 was tried only in `stop`. The scores for seed 4 of ORIGINAL_pytest rest partly on a docs link that I did not open. Each server left alive was ended by its pid.
