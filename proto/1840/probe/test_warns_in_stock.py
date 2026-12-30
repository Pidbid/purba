import warnings
from collections.abc import Hashable

from purba import Fingerprints, Samples, use, warns


class Helper(Samples[int], Fingerprints[int]):
    def sample(self) -> int:
        with warns(UserWarning, match=r"up"):
            warnings.warn("up", UserWarning)
        return 7

    def discard(self, value: int, /) -> None:
        with warns(UserWarning, match=r"down"):
            warnings.warn("down", UserWarning)

    def fingerprint(self, value: int, /) -> Hashable:
        return value


def test_takes(port: int = use(Helper)) -> None:
    got = port + 1
    assert got == 8
