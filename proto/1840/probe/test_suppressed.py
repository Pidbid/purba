import subprocess

from purba import use


def helper() -> int:
    subprocess.Popen(["sleep", "20"])
    return 7


# purba: suppress[unexpected-warning] the helper outlives the fixture
def test_takes(port: int = use(helper)) -> None:
    got = port + 1
    assert got == 8
