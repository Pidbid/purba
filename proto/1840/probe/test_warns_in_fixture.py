import subprocess
import warnings

from purba import use, warns


def helper() -> int:
    with warns(UserWarning, match=r"made"):
        warnings.warn("made", UserWarning)
    return 7


def starts() -> int:
    with warns(ResourceWarning, match=r"still running"):
        subprocess.Popen(["sleep", "20"])
    return 7


def test_user(port: int = use(helper)) -> None:
    got = port + 1
    assert got == 8


def test_process(port: int = use(starts)) -> None:
    got = port + 1
    assert got == 8
