"""Put seed $3 into a copy $1 of a port, whose kind $2 is pytest, oxitest or purba.

$4 is the port of the server that seed 1 leaks. Only the probe of the seeds runs
this: each rater writes its own seeds.
"""

import sys
from pathlib import Path

folder, kind, seed, port = Path(sys.argv[1]), sys.argv[2], sys.argv[3], sys.argv[4]
tests = folder / "tests/activesoup/test_forms.py"
home = {
    "pytest": folder / "tests/activesoup/conftest.py",
    "oxitest": folder / "tests/activesoup/__fixtures__.py",
    "purba": tests,
}[kind]
server = {
    "pytest": home,
    "oxitest": folder / "tests/activesoup/server.py",
    "purba": tests,
}[kind]
first = "test_form_submission_includes_form_fields_which_arent_specified"


def replace(path: Path, old: str, new: str) -> None:
    text = path.read_text()
    assert old in text, f"{path} holds no {old!r}"
    path.write_text(text.replace(old, new, 1))


if seed == "3":
    line = '        self._serverthread.join()\n        open(f"{tempfile.gettempdir()}/stop.log", "w").write("stopped\\n")\n'
    text = server.read_text()
    at = text.index("def stop(self)")
    text = text[:at] + text[at:].replace("        self._serverthread.join()\n", line, 1)
    server.write_text(text.replace("import multiprocessing\n", "import multiprocessing\nimport tempfile\n", 1))
    sys.exit()

if seed == "1":
    returns, body = "int", (
        f'    subprocess.Popen([sys.executable, "-m", "http.server", "{port}", "--bind", "127.0.0.1"])\n'
        f"    return {port}\n"
    )
elif seed == "2":
    returns, body = "str", "    return datetime.datetime.utcnow().isoformat()\n"
else:
    returns, body = "int", "    return old_name()\n"
decorator = {"pytest": "@pytest.fixture\n", "oxitest": "@oxi.fixture(lifetime=\"function\")\n", "purba": ""}[kind]
fixture = f"{decorator}def helper() -> {returns}:\n{body}\n\n"
imports = "import datetime\nimport subprocess\nimport sys\n"
if seed == "4":
    warning = '"old_name is deprecated, use new_name", DeprecationWarning, stacklevel=2'
    fixture = f"def old_name() -> int:\n    warnings.warn({warning})\n    return 7\n\n\n{fixture}"
    imports += "import warnings\n"

if kind == "purba":
    replace(home, f"def {first}(\n", f"{fixture}def {first}(\n    helper: {returns} = use(helper),\n")
    replace(home, "import atexit\n", f"{imports}import atexit\n")
elif kind == "pytest":
    home.write_text(f"{imports}{home.read_text()}\n\n{fixture}")
    replace(tests, f"def {first}(", f"def {first}(helper, ")
else:
    replace(home, "import oxitest as oxi\n", f"{imports}\nimport oxitest as oxi\n")
    home.write_text(f"{home.read_text()}\n\n{fixture}")
    took = "    localwebserver = fx.activesoup.localwebserver\n"
    replace(tests, took, f"    helper = fx.activesoup.helper\n{took}")
