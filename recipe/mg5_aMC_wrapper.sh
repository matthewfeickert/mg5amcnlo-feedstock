#!/bin/sh
# Installed as $PREFIX/bin/mg5_aMC.
#
# MG5aMC's own script starts with '#! /usr/bin/env python3', which runs the
# first python3 on PATH. That is a different Python, without the packages
# MG5aMC needs, if the environment isn't activated or another directory comes
# first on PATH. MG5aMC also calls make, ar, f2py, and other programs by their
# bare names, so the environment has to come first on PATH for them as well.
# The build script writes the absolute prefix below, which conda relocates at
# install time.
# c.f. https://github.com/conda-forge/mg5amcnlo-feedstock/issues/26
#
# Pythia8 needs PYTHIA8DATA to find its settings and particle data. The pythia8
# package sets it only when the environment is activated, and MG5aMC sets it
# itself only for showering NLO events, so set it here unless the caller did.
# A value set by the caller is kept on purpose, so that the caller stays in
# control. If it points at the data of another Pythia8 version, as can happen
# with a value from another environment, Pythia::checkVersion aborts with a
# clear message.
export PYTHIA8DATA="${PYTHIA8DATA:-@PREFIX@/share/Pythia8/xmldoc}"
# Don't end PATH with ':' if it is empty, which would add the current directory
PATH="@PREFIX@/bin${PATH:+:${PATH}}" exec "@PREFIX@/bin/python" "@PREFIX@/MG5_aMC/bin/mg5_aMC" "$@"
