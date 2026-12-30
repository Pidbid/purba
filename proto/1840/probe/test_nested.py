import subprocess
import warnings

from purba import use


def inner() -> int:
    subprocess.Popen(["sleep", "20"])
    return 3


def outer(low: int = use(inner)) -> int:
    return low + 4


def quiet() -> int:
    return 1


def loud() -> int:
    warnings.warn("old name", DeprecationWarning, stacklevel=2)
    return 2


def test_nested(port: int = use(outer), one: int = use(quiet)) -> None:
    got = port + one
    assert got == 8


def test_stacklevel(two: int = use(loud)) -> None:
    got = two + 1
    assert got == 3
