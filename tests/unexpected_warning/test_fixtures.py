import warnings

from purba import Fingerprints, Samples, use


def shelf() -> int:
    warnings.warn("inner", UserWarning)
    return 1


def library(books: int = use(shelf)) -> int:
    return books + 1


def leaves_open() -> int:
    file = open("pyproject.toml")
    return len(file.read(1))


class Drawer(Samples[int], Fingerprints[int]):
    def sample(self) -> int:
        return 0

    def discard(self, value: int, /) -> None:
        warnings.warn("thrown away", UserWarning)

    def fingerprint(self, value: int, /) -> object:
        return value


def shout() -> int:
    warnings.warn("loud", UserWarning)
    return 1


def test_inner(books: int = use(library)) -> None:
    got = books
    assert got == 2


def test_no_line(read: int = use(leaves_open)) -> None:
    got = read
    assert got == 1


def test_stock(n: int = use(Drawer)) -> None:
    got = n
    assert got == 0


# The test expects the warning of its own line alone, so the rule follows that one.
def test_each(books: int = use(library), n: int = use(Drawer)) -> None:
    got = books + n + shout()
    assert got == 3
