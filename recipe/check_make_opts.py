"""
Check that make_opts, which MG5aMC rewrites in place, is marked as not to be
linked from the package cache, and that it isn't.

Usage: python check_make_opts.py
"""

import json
import os
from pathlib import Path

MAKE_OPTS = "MG5_aMC/Template/LO/Source/make_opts"

prefix = Path(os.environ["PREFIX"])
# Select the record by package name, as 'mg5amcnlo-*.json' also matches the
# records of other packages, such as mg5amcnlo-pythia8-interface
records = [json.loads(p.read_text()) for p in (prefix / "conda-meta").glob("*.json")]
(meta,) = [record for record in records if record.get("name") == "mg5amcnlo"]

no_link = [
    p.get("no_link") for p in meta["paths_data"]["paths"] if p["_path"] == MAKE_OPTS
]
assert no_link == [True], f"no_link of {MAKE_OPTS} in conda-meta: {no_link}"

n_links = (prefix / MAKE_OPTS).stat().st_nlink
assert n_links == 1, f"{MAKE_OPTS} has {n_links} links"
print(f"{MAKE_OPTS} is not linked from the package cache")
