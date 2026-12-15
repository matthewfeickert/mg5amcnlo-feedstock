"""
Check the weights that NLO mode reweighting (reweight_card_nlo.dat) wrote.

Usage: python check_nlo_reweight.py <events.lhe.gz>
"""

import gzip
import math
import re
import sys

N_EVENTS = 100
WEIGHT_ID = "mz92_nlo"
# Raising M_Z from 91.188 to 92 GeV lowers the cross section of
# p p > e+ e- [QCD] (sum of the new weights over the sum of the central weights
# of about 0.946 on linux-64, linux-aarch64 and osx-arm64). The band allows for
# differences between platforms, but fails for weights that are zero, wrong by
# a large factor, or unchanged, as for a reweighting that changes nothing.
RATIO_MIN, RATIO_MAX = 0.90, 0.99

with gzip.open(sys.argv[1], "rt") as f:
    lhe = f.read()

events = re.findall(r"<event[^>]*>(.*?)</event>", lhe, re.DOTALL)
# The central weight is the third entry of the first line of an event (XWGTUP)
central = [float(event.strip().splitlines()[0].split()[2]) for event in events]
new = [float(w) for w in re.findall(rf"<wgt id='{WEIGHT_ID}'>\s*(\S+?)\s*</wgt>", lhe)]

assert len(events) == N_EVENTS, f"{len(events)} events instead of {N_EVENTS}"
assert len(new) == N_EVENTS, f"{len(new)} '{WEIGHT_ID}' weights for {N_EVENTS} events"
assert all(math.isfinite(w) for w in new), f"'{WEIGHT_ID}' weights that are not finite"

ratio = sum(new) / sum(central)
print(f"sum of '{WEIGHT_ID}' weights / sum of central weights: {ratio:.4f}")
assert RATIO_MIN < ratio < RATIO_MAX, (
    f"ratio {ratio:.4f} outside of ({RATIO_MIN}, {RATIO_MAX})"
)
