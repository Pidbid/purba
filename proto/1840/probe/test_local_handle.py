import subprocess

from purba import use


def helper() -> int:
    server = subprocess.Popen(["sleep", "20"])
    return server.pid * 0 + 7


def test_takes(port: int = use(helper)) -> None:
    got = port + 1
    assert got == 8
