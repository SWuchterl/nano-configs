#!/bin/bash
# Scouting NanoAOD (central @ScoutFromMini) + AK15 jets, for 2024 data and MC from MiniAOD.
# Needs CMSSW_15_0_17 with the merge topic SWuchterl:dev/CMSSW_15_0_17_scoutingNanoAK15 (see README_scoutingNanoAK15.md).
# Writes mc_2024_scoutingNanoAK15_NANO.py and data_2024_scoutingNanoAK15_NANO.py.

cmsDriver.py mc_2024_scoutingNanoAK15 --mc --era Run3_2024 --step NANO:@ScoutFromMini \
    --customise PhysicsTools/NanoAOD/custom_run3scouting_cff.addScoutingGenTablesMC \
    --conditions 150X_mcRun3_2024_realistic_v2 --datatier NANOAODSIM --eventcontent NANOAODSIM \
    --fileout file:nano.root --filein file:inMINIAOD.root --python_filename mc_2024_scoutingNanoAK15_NANO.py \
    --no_exec -n -1 --nThreads 1

cmsDriver.py data_2024_scoutingNanoAK15 --data --era Run3_2024 --step NANO:@ScoutFromMini \
    --conditions 150X_dataRun3_v2 --datatier NANOAOD --eventcontent NANOAOD \
    --fileout file:nano.root --filein file:inMINIAOD.root --python_filename data_2024_scoutingNanoAK15_NANO.py \
    --no_exec -n -1 --nThreads 1
