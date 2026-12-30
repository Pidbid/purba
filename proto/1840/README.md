# The blind rating of the line of a warning that a fixture gives. Never merge.

Three raters, each in a fresh context, scored five versions of activesoup's `tests/test_forms.py` at `3ae6c830` on criterion 8, "what the line tells", for each of three seeds.
The three purba versions run one port, and differ only in the words of the line of a warning that a fixture or the undo of a stock gives:

- **A**, the words of `main`: `the build of its inputs gave …, and a test expects a warning by warns`. A wheel of `c11349e7`.
- **B**, no hint: `the build of its inputs gave …`. A wheel of `d9975740`.
- **C**, words that name the fixture: `line 7 of helper gave …, and a fixture expects a warning by a warns of its own`. A wheel of `bfadb76b`.

pytest is the original, and oxitest 4.0.0 is a port.
[The spec](https://github.com/kalonji-tools/purba/issues/1840#issuecomment-8214801645) names the criterion and the seeds.

**A round compares only with itself.**

## The scores

5 is best. Each cell is the mean of the three raters, then each rater's score, rater 1 · rater 2 · rater 3 ([`ratings/means.sh`](ratings/means.sh), [`ratings/means.txt`](ratings/means.txt)).

| criterion 8, by seed | pytest | oxitest | A | B | C |
|---|--:|--:|--:|--:|--:|
| 1. a fixture starts a server, and nothing ends it | 1.00 (1 · 1 · 1) | 2.00 (2 · 2 · 2) | 2.00 (2 · 2 · 2) | 3.00 (3 · 3 · 3) | 4.00 (4 · 4 · 4) |
| 2. a fixture makes a deprecated call | 5.00 (5 · 5 · 5) | 3.00 (3 · 3 · 3) | 3.67 (4 · 3 · 4) | 4.67 (5 · 4 · 5) | 5.00 (5 · 5 · 5) |
| 3. the step after the test leaves a file open | 1.00 (1 · 1 · 1) | 1.00 (1 · 1 · 1) | 3.00 (3 · 3 · 3) | 4.00 (4 · 4 · 4) | 4.00 (4 · 4 · 4) |
| the mean of the three seeds | 2.33 | 2.00 | 2.89 | 3.89 | 4.33 |

## Strong and weak points

- **pytest.** Strong: seed 2 gives the test, the file, the line, the source line and the call to use instead (3 of 3). Weak: seeds 1 and 3 print no line and exit 0 (3 of 3).
- **oxitest.** Strong: on seed 1, a box under the test's name says that a subprocess still runs (3 of 3). Weak: no warning has a file, a line or a fixture (3 of 3); seed 3 prints nothing (3 of 3); its own `fork()` warning stands beside the real one (3 of 3).
- **A.** Strong: seeds 2 and 3 name the right line (3 of 3). Weak: its hint fails. Each rater put a `warns` in the test, and the test stayed blocked with the same line and got new `[second-path]` lines (3 of 3).
- **B.** Strong: seeds 2 and 3 name the right line, and no word misleads (3 of 3). Weak: it names no fixture, so seed 1 gives only `subprocess.py:1127` for a test with two inputs (3 of 3).
- **C.** Strong: it is the only one that names the fixture, and the only one that gives a line of the tester's file on seed 1 (3 of 3). Weak: its hint can hide the fault. A `warns` in the fixture gives a passed run with the server alive on seed 1, and with the file open on seed 3 (3 of 3). Rater 2 took a point off for that on both seeds. On seed 3 the line starts with the line that calls, and not with the line to change (raters 1 and 3).

## A fourth line, which no rater saw

**D** is C with no hint: `line 7 of helper gave ResourceWarning: … (…/subprocess.py:1127)`.
`9cf67828` builds it, after raters 2 and 3 found the weak point of C.
[`probe/out-D.txt`](probe/out-D.txt) holds what it prints for each module of [`probe/`](probe), and [`probe/out-C.txt`](probe/out-C.txt) holds the same for C.
It has no score in this round. [The second round](round2/README.md) rates it beside C.

## Found, and not about a form of this rating

- **A server whose `Popen` object the fixture keeps gives no line**, and the run passes with the server alive (raters 1 and 3). [purba ends each child that the process of a case leaves alive, and prints the line of a process left alive](https://github.com/kalonji-tools/purba/issues/1786) builds that line.
- **A `warns` that sees no warning gets no line of its own in a blocked test**, only `[second-path]` lines (raters 2 and 3). In a test whose inputs give no warning, `main` prints `the warns at line 11 expects ResourceWarning matching 'still running', and the statement did not warn it`.
- **On seed 3, Python's own text of the warning stands above each line** (3 of 3). It comes from the port's `atexit`, which stops the server a second time (rater 2).
- **On seed 3, the log file lands in the run's `TMPDIR`**, and `FORM.md` says that `tempfile` points into a directory for each case (raters 1 and 2). Nobody checked whether the undo or the `atexit` wrote it.
- **`@oxi.fixture` with no `lifetime` stops an oxitest run with a `TypeError` that names no file** (raters 1 and 2).

## How it ran

| what | where |
|---|---|
| the runner | purba: wheels of `c11349e7` (A), `d9975740` (B) and `bfadb76b` (C), each built in a fresh clone ([`ratings/build-wheel.sh`](ratings/build-wheel.sh)); oxitest: the wheel of `731c2b3f` that [the rating of the line of a load](https://github.com/kalonji-tools/purba/blob/6dae4f4f/proto/1838/README.md) built |
| the rules | [`rules/FORM_A.md`](rules/FORM_A.md), [`rules/FORM_B.md`](rules/FORM_B.md) and [`rules/FORM_C.md`](rules/FORM_C.md): the sheet of [the rating of the line of a load](https://github.com/kalonji-tools/purba/blob/6dae4f4f/proto/1838/rules/FORM_A.md), with a section on warnings in place of the one on processes left alive; the three differ in one example line |
| the ports | [`ports/`](ports), as that rating left them; A, B and C run the same purba port |
| the venv | CPython 3.12.14, pytest 9.2.0, loguru 0.8.0, activesoup 0.3.1, Flask 3.1.3 and requests 2.34.2, with each purba wheel in a venv of its own ([`ratings/mkvenv.sh`](ratings/mkvenv.sh)) |
| the seeds | in [`ratings/RATER_PROMPT.md`](ratings/RATER_PROMPT.md); [`ratings/seedprobe.out`](ratings/seedprobe.out) shows each one on each version, by [`ratings/seedprobe.sh`](ratings/seedprobe.sh) |
| the raters | [`ratings/RATER_PROMPT.md`](ratings/RATER_PROMPT.md), [`ratings/KEY.txt`](ratings/KEY.txt), [`ratings/build_blind.sh`](ratings/build_blind.sh), [`ratings/leakcheck.txt`](ratings/leakcheck.txt); scores in [`ratings/rater1_scores.md`](ratings/rater1_scores.md), [`rater2_scores.md`](ratings/rater2_scores.md), [`rater3_scores.md`](ratings/rater3_scores.md) |

Where the rating departs from the steps, or can mislead:

- **No fresh context ported a file in this round.** The ports are those of an older round, because the form of a test did not change.
- **Each rater got a server port of its own**, 60123, 61123 or 62123, because the three ran at the same time.
- **The rules sheet tells each purba version that `warns` works in a fixture.** A tester on `main` reads that nowhere, so A and B can score higher here than they would there.
- **`ports/candidate/NOTES.md` names a line `[process-left-alive]`,** which no version of this round prints.
- **The raters are agents of one model.**
