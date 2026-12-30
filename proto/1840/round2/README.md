# The second blind rating of the line of a warning that a fixture gives. Never merge.

Three new raters, each in a fresh context, scored four versions of activesoup's `tests/test_forms.py` at `3ae6c830` on criterion 8, "what the line tells", for each of four seeds.
The two purba versions run one port, and differ only in the end of the line of a warning that a fixture or the undo of a stock gives:

- **C**, name and hint, the best line of [the first round](../README.md): `line 7 of helper gave …, and a fixture expects a warning by a warns of its own`. A wheel of `bfadb76b`.
- **D**, name and no hint: `line 7 of helper gave …`. A wheel of `9cf67828`.

pytest is the original, and oxitest 4.0.0 is a port.
[The spec](https://github.com/kalonji-tools/purba/issues/1840#issuecomment-8215395242) names the criterion and the seeds.

**A round compares only with itself.** No score here joins a score of the first round.

## The scores

5 is best. Each cell is the mean of the three raters, then each rater's score, rater 1 · rater 2 · rater 3 ([`means.sh`](means.sh), [`means.txt`](means.txt)).

| criterion 8, by seed | pytest | oxitest | C | D |
|---|--:|--:|--:|--:|
| 1. a fixture starts a server, and nothing ends it | 1.33 (1 · 2 · 1) | 2.67 (3 · 3 · 2) | 3.00 (3 · 3 · 3) | 4.00 (4 · 4 · 4) |
| 2. a fixture makes a deprecated call | 5.00 (5 · 5 · 5) | 3.67 (4 · 4 · 3) | 4.00 (4 · 4 · 4) | 5.00 (5 · 5 · 5) |
| 3. the step after the test leaves a file open | 1.00 (1 · 1 · 1) | 1.00 (1 · 1 · 1) | 3.67 (4 · 4 · 3) | 4.67 (5 · 5 · 4) |
| 4. a fixture calls an old name on purpose | 3.67 (4 · 3 · 4) | 2.00 (2 · 2 · 2) | 4.33 (5 · 4 · 4) | 3.00 (3 · 3 · 3) |
| the mean of the four seeds | 2.75 | 2.33 | 3.75 | 4.17 |

Each rater scored D above C on seeds 1, 2 and 3, and C above D on seed 4.

**The mean of the four seeds depends on the mix of the seeds.** In three of them the code is wrong, and in one the warning is wanted. With one seed of each kind, C could win.

## Strong and weak points

- **pytest.** Strong: seeds 2 and 4 give the test, the file, the line and the source line (3 of 3). Weak: seeds 1 and 3 print no line of the fault and exit 0 (3 of 3). On seed 4 only a link to pytest's docs leads to a way to expect the warning (3 of 3).
- **oxitest.** Strong: on seed 1, a box under the test's name says that a subprocess still runs (3 of 3). Weak: no warning has a file, a line or a fixture (3 of 3); seed 3 prints nothing (3 of 3).
- **C.** Strong: on seed 4 its hint names the repair, and that repair works (3 of 3). Weak: the hint is the same for each warning. On seeds 1 to 3, a tester who follows it gets a passed run with the fault still there, and on seed 1 the server stays alive (3 of 3). The hint reads as a statement and not as a thing to do (raters 2 and 3), and it is hard to read for a tester who does not know `warns` (rater 1).
- **D.** Strong: it names the test, the fixture and the line on each seed (3 of 3), and nothing in it points to a wrong repair on seeds 1 to 3 (rater 3). Weak: on seed 4 it says nothing of a way to expect the warning. Each rater first put a `warns` in the test, and got the same line again (3 of 3). On seed 1, the path in brackets is Python's `subprocess.py` (3 of 3).

## Found, and not about a form of this rating

- **A server whose `Popen` object the fixture keeps gives no line** (3 of 3). [purba ends each child that the process of a case leaves alive, and prints the line of a process left alive](https://github.com/kalonji-tools/purba/issues/1786) builds that line.
- **`tempfile` points into the shared temporary directory in `discard`**, and `FORM.md` says that each case has its own (3 of 3). [Each case gets a temporary directory of its own](https://github.com/kalonji-tools/purba/issues/1788) builds it.
- **A `warns` by its type alone passes in a fixture** (raters 1 and 3). [The run refuses no `raises` or `warns` that a fixture's build enters](https://github.com/kalonji-tools/purba/blob/c11349e7/docs/decisions/a-raises-or-a-warns-in-a-helper-of-the-test-module-is-a-project-error.md?plain=1#L40), so `FORM.md` says too much.
- **oxitest drops a warning of a fixture that a test takes as a `Fixture[T]` parameter** (3 of 3). The raters scored the port's own way, through `fx`.

## How it ran

| what | where |
|---|---|
| the runner | wheels of `bfadb76b` (C) and `9cf67828` (D), by [`../ratings/build-wheel.sh`](../ratings/build-wheel.sh), and the oxitest wheel of the first round |
| the rules | [`rules/FORM_C.md`](rules/FORM_C.md) and [`rules/FORM_D.md`](rules/FORM_D.md): the sheet of the first round without its sentence that `warns` works in a fixture; the two differ in one example line |
| the ports and the venv | [`../ports/`](../ports) and [`../ratings/mkvenv.sh`](../ratings/mkvenv.sh), as in the first round, on CPython 3.12.14 |
| the seeds | in [`RATER_PROMPT.md`](RATER_PROMPT.md); [`seedprobe.out`](seedprobe.out) shows each one on each version, by [`seedprobe.sh`](seedprobe.sh) |
| the raters | [`RATER_PROMPT.md`](RATER_PROMPT.md), [`KEY.txt`](KEY.txt), [`build_blind.sh`](build_blind.sh), [`leakcheck.txt`](leakcheck.txt), which is empty because it found nothing; scores in [`rater1_scores.md`](rater1_scores.md), [`rater2_scores.md`](rater2_scores.md), [`rater3_scores.md`](rater3_scores.md) |

What can mislead:

- **No fresh context ported a file in this round.** The ports are those of an older round, because the form of a test did not change.
- **Each rater got a server port of its own**, 60123, 61123 or 62123, because the three ran at the same time.
- **The raters are agents of one model.**
