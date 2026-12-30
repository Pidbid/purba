import warnings

from purba import use, warns


def loud() -> int:
    warnings.warn("made", UserWarning)
    return 2


def raises() -> int:
    raise ValueError("no port")


def both() -> int:
    warnings.warn("again", UserWarning)
    return 1


def test_build_and_act(two: int = use(loud)) -> None:
    got = two + both()
    assert got == 3


def test_raised(two: int = use(raises)) -> None:
    got = two + 1
    assert got == 3
