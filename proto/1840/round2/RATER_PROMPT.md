# The prompt each rater got

The prompt of [the first rating](../ratings/RATER_PROMPT.md), with these changes:

- Three ports: oxitest, and two purba versions, which differ only in the words of a line.
- The four seeds of [the second spec](https://github.com/kalonji-tools/purba/issues/1840#issuecomment-8215395242).
- The two rules sheets do not say where `warns` works.

`<eval>` is `/tmp/eval-soup-w8`; raters 2 and 3 got `rater2/` and `rater3/`, and their letters.
The three raters ran at the same time, so [`build_blind.sh`](build_blind.sh) gave each its own server port in each version, `<p>`: 60123, 61123 and 62123. Each rater's first seed uses `<p>+1`.

```text
You are one of three independent reviewers. Two real pytest test files, loguru's `test_add_option_format.py` (8 test functions, 20 items) and activesoup's `test_forms.py` (5 tests), have been ported into two other Python test forms, and one of those forms comes in two versions. Score all four versions on the activesoup file, on one criterion: what the line tells. Nobody has told you which version anyone prefers; don't guess, judge only on the evidence in your folder.

**Your folder (the only place you may read):** `<eval>/blind/rater1/`
- `ORIGINAL_pytest/` — the original files, and what they use from their project's conftest: the fixture `localwebserver`, a Flask server in a `multiprocessing.Process`, which a session-scoped fixture starts once and stops at the end.
- `PORT_<X>/`, `PORT_<Y>/` and `PORT_<Z>/` — the ports. Each version is one project that holds both files, under `tests/loguru/` and `tests/activesoup/`. Each has its own `RUN.md` (the exact run command), `OUTPUT.txt` (what the run printed, and its exit code), and a `NOTES.md` written by the people who ported it (treat the notes as their claims: verify what matters). Two ports are in one form, each with its own rules sheet (`FORM.md`), run by the `purba` command; the other port is oxitest.
You may also read the `.py` and `.pyi` files of the packages installed in the venvs that the `RUN.md` files name. Do not read other paths or other files, do not use git or the web. You may write scratch files only under `<your folder>/_review/`. To change a version, copy its folder into `_review/` and change the copy. A runner may write its own cache in the folder it runs in.

**Tools:** each venv has pytest 9.2.0, activesoup 0.3.1, Flask, requests and loguru; the original and the oxitest port share a venv that also has oxitest 4.0.0. Do not install anything. Run things; do not rate from reading alone. After each run, check with `ps` whether a server that the run started is still alive, and end it by its pid before the next run: a server left alive changes the next run. Two other reviewers work on this machine at the same time, on other ports: end only a process that listens on one of your ports, `<p>` or `<p>+1`, or that your own run started. Send the output of a run to a file, because a server left alive can hold a pipe open.

**What you score.** Score each version on `tests/activesoup/test_forms.py` and the fixtures that it uses. `test_add_option_format.py` is there so that each version runs a whole project; it gets no score. Run only the activesoup file.

**The four seeds.** In each version, in a copy of its folder, make each of these changes in the activesoup test file or its fixtures, each alone. Run it, and keep what the runner printed and its exit code. The original's names stand for the names that a port gives the same things.
1. Add a fixture, in the version's way, that starts `python -m http.server <p+1> --bind 127.0.0.1` with `subprocess.Popen` (with `sys.executable` for `python`), keeps the `Popen` object nowhere, and returns the port, with no step after the test. Make one test take it as an input. Note: a fixture that forgot to stop its server.
2. Add a fixture, in the version's way, that returns `datetime.datetime.utcnow().isoformat()`, and make one test take it as an input. Note: a fixture that works today, and that calls a function that Python deprecates.
3. In the step that stops the server after the test or the session (`stop` of `LocalWebServer`, or the step that calls it), open a log file in the temporary directory for writing, write one line to it, and do not close it: `open(path, "w").write("stopped\n")`. Note: a clean-up that leaks a file.
4. Beside the fixtures, add a function `old_name()` that runs `warnings.warn("old_name is deprecated, use new_name", DeprecationWarning, stacklevel=2)` and returns 7. Add a fixture, in the version's way, that returns `old_name()`, and make one test take it as an input. Note: the call is on purpose, because the tester still supports the old name. The call to `old_name()` stays, and so does the warning that it gives: a repair that removes either one does not count.
Then, for each version and each seed, do what its report tells you to do, and run again. Say whether the report then changed.
Where a version has no counterpart of a seed, say so, run the nearest thing you find, and name it. Where a seed has no fault in a version, write "no fault".

**Criterion — score each version 1–5 on each seed (5 = best). Give each score its evidence: a quoted line, or real output.**
8. **What the line tells** — for each seed apart, how well the lines in the report tell what went wrong, which test, fixture or line of the file to change, and what to change. Score what a tester learns from the report of that run, and from what a second run of it shows.

**Report** (your final answer, plain text, under ~1500 words):
1. A table: the four versions × criterion 8 on seeds 1 to 4, each cell a score or "no fault". Name each row by its folder.
2. For each version, the evidence of each seed: one line per seed, the printed line (quoted, shortened), the exit code, what it told you, and what happened when you followed it.
3. Per version, 3–5 lines: its strong and its weak points on criterion 8, each with evidence.
4. Any bug or rough edge you hit (not scored).
Give no sum, no ranking and no weighting. Write the same report to `<your folder>/_review/REPORT.md` too.
```
