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
# Raising M_Z from 91.188 to 92 GeV raises the cross section of p p > e+ e-
# [QCD] by about 3%: the sum of the new weights over the sum of the central
# weights is 1.030 for 2000 events. For 100 events the ratio spreads with a
# standard deviation of about 0.05 between samples (seeds), so a band that holds
# for every seed must contain 1 and can't tell a reweighting that changes
# nothing. The band only catches weights that are zero or wrong by a large
# factor, and the check of the single events below catches unchanged ones.
RATIO_MIN, RATIO_MAX = 0.8, 1.3
# The new weight differs from the central one by more than this for 1995 of
# 2000 events, and is the same for all of them if the reweighting does nothing
MIN_RELATIVE_CHANGE = 1e-3
MIN_CHANGED_EVENTS = 90

with gzip.open(sys.argv[1], "rt") as f:
    lhe = f.read()

events = re.findall(r"<event[^>]*>(.*?)</event>", lhe, re.DOTALL)
# The central weight is the third entry of the first line of an event (XWGTUP)
central = [float(event.strip().splitlines()[0].split()[2]) for event in events]
new = [float(w) for w in re.findall(rf"<wgt id='{WEIGHT_ID}'>\s*(\S+?)\s*</wgt>", lhe)]

assert len(events) == N_EVENTS, f"{len(events)} events instead of {N_EVENTS}"
assert len(new) == N_EVENTS, f"{len(new)} '{WEIGHT_ID}' weights for {N_EVENTS} events"
assert all(math.isfinite(w) for w in new), f"'{WEIGHT_ID}' weights that are not finite"

n_changed = sum(
    abs(w_new / w - 1) > MIN_RELATIVE_CHANGE for w_new, w in zip(new, central)
)
print(f"events with a '{WEIGHT_ID}' weight different from the central one: {n_changed}")
assert n_changed >= MIN_CHANGED_EVENTS, (
    f"only {n_changed} of {N_EVENTS} events with a changed weight"
)

ratio = sum(new) / sum(central)
print(f"sum of '{WEIGHT_ID}' weights / sum of central weights: {ratio:.4f}")
assert RATIO_MIN < ratio < RATIO_MAX, (
    f"ratio {ratio:.4f} outside of ({RATIO_MIN}, {RATIO_MAX})"
)
