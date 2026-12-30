import subprocess
from collections.abc import Hashable

from purba import Fingerprints, Samples, use


class Helper(Samples[int], Fingerprints[int]):
    def sample(self) -> int:
        return 7

    def discard(self, value: int, /) -> None:
        subprocess.Popen(["sleep", "20"])

    def fingerprint(self, value: int, /) -> Hashable:
        return value


def test_takes(port: int = use(Helper)) -> None:
    got = port + 1
    assert got == 8
