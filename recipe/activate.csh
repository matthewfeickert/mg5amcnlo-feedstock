#!/usr/bin/env csh

if ($?FFLAGS) then
	setenv _CONDA_BACKUP_FFLAGS "${FFLAGS}"
endif
if ($?FORTRANFLAGS) then
	setenv _CONDA_BACKUP_FORTRANFLAGS "${FORTRANFLAGS}"
endif
if ($?DEBUG_FFLAGS) then
	setenv _CONDA_BACKUP_DEBUG_FFLAGS "${DEBUG_FFLAGS}"
endif
if ($?DEBUG_FORTRANFLAGS) then
	setenv _CONDA_BACKUP_DEBUG_FORTRANFLAGS "${DEBUG_FORTRANFLAGS}"
endif

# https://github.com/conda-forge/mg5amcnlo-feedstock/issues/11
# csh aborts on undefined variables, so they have to be checked
if ($?FFLAGS) then
	setenv FFLAGS "${FFLAGS} -std=legacy"
else
	setenv FFLAGS "-std=legacy"
endif
if ($?FORTRANFLAGS) then
	setenv FORTRANFLAGS "${FORTRANFLAGS} -std=legacy"
else
	setenv FORTRANFLAGS "-std=legacy"
endif
if ($?DEBUG_FFLAGS) then
	setenv DEBUG_FFLAGS "${DEBUG_FFLAGS} -std=legacy"
else
	setenv DEBUG_FFLAGS "-std=legacy"
endif
if ($?DEBUG_FORTRANFLAGS) then
	setenv DEBUG_FORTRANFLAGS "${DEBUG_FORTRANFLAGS} -std=legacy"
else
	setenv DEBUG_FORTRANFLAGS "-std=legacy"
endif
