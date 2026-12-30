import os
import subprocess
import threading


def adopted() -> bool:
    """Starts a double fork, and takes the status of any child."""
    subprocess.run(["sh", "-c", "sleep 0 &"], check=True)
    pid, _ = os.wait()
    return pid > 0


# The thread makes a replay read the second expectation.
def test_waits() -> None:
    threading.Thread(target=threading.Event().wait, daemon=True).start()
    got = [adopted()]
    assert got == [True]
    assert len(got) == 1
