#!/usr/bin/env bash
# Compare the MadLoop one-loop virtual of p p > t t~ [virt=QCD] computed with
# Ninja (6), CutTools (1) and COLLIER (7) alone, at fixed phase-space points.
# Usage: compare_reduction.sh <workdir>
set -euo pipefail

workdir="${1:?usage: compare_reduction.sh <workdir>}"
mkdir -p "${workdir}"
cd "${workdir}"

cat > gen.mg5 <<'EOF'
set automatic_html_opening False
generate p p > t t~ [virt=QCD]
output standalone ttbar_virt
EOF
mg5_aMC gen.mg5 > gen.log 2>&1
test -d ttbar_virt/SubProcesses/P2_gg_ttx

# Fixed phase-space points (E px py pz per particle) for 2 -> t t~, m_t = 173 GeV
python - <<'EOF'
import math
mt = 173.0
for i, (sqrts, cth) in enumerate(
    [(400.0, 0.3), (1000.0, -0.7), (1000.0, 0.9), (3000.0, 0.1), (3000.0, -0.95)]
):
    e = sqrts / 2
    p = math.sqrt(e**2 - mt**2)
    sth, phi = math.sqrt(1 - cth**2), 0.4
    k = (p * sth * math.cos(phi), p * sth * math.sin(phi), p * cth)
    rows = [(e, 0, 0, e), (e, 0, 0, -e), (e, *k), (e, *(-x for x in k))]
    with open(f"ps_{i}.input", "w") as f:
        for r in rows:
            f.write(" ".join(f"{x:.17e}" for x in r) + "\n")
EOF

params=ttbar_virt/SubProcesses/MadLoop5_resources/MadLoopParams.dat
# Turn off helicity filtering: a filter learned at one phase-space point can
# fail its double check at the next one, which puts MadLoop back into its
# initialization stage, where it reports no accuracy or library used
python - "${params}" <<'EOF2'
import sys
path = sys.argv[1]
lines = open(path).read().splitlines()
for key, value in [("#HelicityFilterLevel", "0"), ("#DoubleCheckHelicityFilter", ".false.")]:
    lines[lines.index(key) + 1] = value
open(path, "w").write("\n".join(lines) + "\n")
EOF2
for proc in P0_uux_ttx P2_gg_ttx; do
  (
    cd "ttbar_virt/SubProcesses/${proc}"
    sed -i.bak 's/PARAMETER (READPS = .FALSE.)/PARAMETER (READPS = .TRUE.)/' check_sa.f
    grep -q 'PARAMETER (READPS = .TRUE.)' check_sa.f
    make -j"${CPU_COUNT:-4}" check > make.log 2>&1
  )
done

printf '%-11s %-3s %-8s %25s %25s %25s %10s %4s\n' \
  process pt lib "finite/(Born*as/2pi)" "1eps/(Born*as/2pi)" "2eps/(Born*as/2pi)" acc U
status=0
for proc in P0_uux_ttx P2_gg_ttx; do
  for ps in ps_*.input; do
    for lib in 6 1 7; do
      # Use only this reduction library (Ninja=6, CutTools=1, COLLIER=7)
      python - "${params}" "${lib}" <<'EOF'
import sys
path, lib = sys.argv[1], sys.argv[2]
lines = open(path).read().splitlines()
i = lines.index("#MLReductionLib")
lines[i + 1] = lib
open(path, "w").write("\n".join(lines) + "\n")
EOF
      (
        cd "ttbar_virt/SubProcesses/${proc}"
        cp "../../../${ps}" PS.input
        rm -f result.dat
        ./check > "check_${ps%.input}_lib${lib}.log" 2>&1
      )
      res="ttbar_virt/SubProcesses/${proc}/result.dat"
      f=$(awk '$1=="FIN"{print $2}' "${res}")
      e1=$(awk '$1=="1EPS"{print $2}' "${res}")
      e2=$(awk '$1=="2EPS"{print $2}' "${res}")
      acc=$(awk '$1=="ACC"{print $2}' "${res}")
      u=$(( $(awk '$1=="RETCODE"{print $2}' "${res}") % 10 ))
      printf '%-11s %-3s %-8s %25s %25s %25s %10s %4s\n' \
        "${proc}" "${ps//[!0-9]/}" "${lib}" "${f}" "${e1}" "${e2}" "${acc}" "${u}"
      # U: 6/8 Ninja double/quad, 1/9 CutTools double/quad, 7 COLLIER
      case "${lib}:${u}" in
        6:6|6:8|1:1|1:9|7:7) ;;
        *) echo "ERROR: library ${lib} was not the one used (U=${u})"; status=1 ;;
      esac
      # Plain variables, as macOS ships bash 3.2 without associative arrays
      printf -v "fin_${lib}" '%s' "${f}"
    done
    python - "${fin_6}" "${fin_1}" "${fin_7}" <<'EOF' || status=1
import sys
ninja, cuttools, collier = map(float, sys.argv[1:])
for name, other in [("CutTools", cuttools), ("COLLIER", collier)]:
    rel = abs(ninja - other) / abs(other)
    print(f"    Ninja vs {name}: relative difference of finite part {rel:.2e}")
    if rel > 1e-6:
        sys.exit("ERROR: Ninja disagrees with " + name)
EOF
  done
done
exit "${status}"
