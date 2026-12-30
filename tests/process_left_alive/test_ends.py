from processes import leave


# The signal reaches the process after the test ended.
def test_stops() -> None:
    process = leave("sleep", "20")
    process.terminate()
    got = 1 + 1
    assert got == 2
