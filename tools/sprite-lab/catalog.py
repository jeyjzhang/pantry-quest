"""Loads every dish (dishes.py + packs/*.py) and checks keywords.

    python3 catalog.py            # list problems, exit 1 if any
"""
import importlib, os, re, sys
from kit import REGISTRY

HERE = os.path.dirname(os.path.abspath(__file__))


def load(only=None):
    importlib.import_module("dishes")
    for f in sorted(os.listdir(os.path.join(HERE, "packs"))):
        if f.endswith(".py") and f != "__init__.py":
            importlib.import_module("packs." + f[:-3])
    items = list(REGISTRY.values())
    if only:
        items = [d for d in items if d.fn.__module__.split(".")[-1] == only]
    return items


def problems(items):
    out, seen = [], {}
    for d in items:
        if not d.keywords:
            out.append(f"{d.id}: no keywords")
        for k in d.keywords:
            if not re.fullmatch(r"[a-z]+( [a-z]+)*", k):
                out.append(f"{d.id}: keyword {k!r} must be lower-case letters and single spaces")
            key = k[:-1] if k.endswith("s") and not k.endswith("ss") else k
            if key in seen and seen[key] != d.id:
                out.append(f"keyword {k!r} is used by both {seen[key]} and {d.id}")
            seen[key] = d.id
    return out


if __name__ == "__main__":
    items = load(sys.argv[1] if len(sys.argv) > 1 else None)
    bad = problems(items)
    print(f"{len(items)} dishes")
    print("\n".join(bad) or "no keyword problems")
    sys.exit(1 if bad else 0)
