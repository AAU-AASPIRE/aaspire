"""The packages the workspace's Python parts need from PyPI, one per line, for clone.ps1 and clone.sh (--install):

    python workspace/dependencies.py > requirements.txt

Read from each repository's own pyproject.toml (with its tests' extras) or requirements.txt, beside this one. What
a pyproject names by an address (``aaspire-tools @ git+https://...``) is one of the parts: they are installed
editable from here, so that they use each other as they are checked out.
"""
from pathlib import Path
import re
import tomllib

ROOT = Path(__file__).resolve().parents[2]
PROJECTS = {"aas-model": ["dev"], "iec61499-mgmt-py": ["test"], "aaspire-tools": ["test", "learn"], "aaspire-mas": ["test"]}
LISTS = ["planar-controller/requirements.txt", "iec61499-opcua-hmi/requirements.txt", "deploy/requirements.txt",
         "pddl-planner/deployment/docker/requirements.txt"]          # the planner runs in modorder's own process
NOT_USED = {"up-pyperplan", "up-fast-downward"}                       # engines of the older FOND pipeline


def needed(root: Path = ROOT) -> list[str]:
    found = []
    for name, extras in PROJECTS.items():
        project = tomllib.loads((root / name / "pyproject.toml").read_text(encoding="utf-8"))["project"]
        found += project.get("dependencies", [])
        for extra in extras:
            found += project.get("optional-dependencies", {}).get(extra, [])
    for name in LISTS:
        found += re.sub(r"#.*", "", (root / name).read_text(encoding="utf-8")).split("\n")
    return sorted({line.strip() for line in found if line.strip() and " @ " not in line and line.strip() not in NOT_USED})


if __name__ == "__main__":
    print("\n".join(needed()))
