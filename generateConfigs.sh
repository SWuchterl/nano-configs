#! /bin/bash

# technically CMSSW_15_0_15_patch4 but we use the same for 15_0_17

DDD_MAGFIELD=${DDD_MAGFIELD:-0}
for arg in "$@"; do
    [[ ${arg} == "--ddd-magfield" ]] && DDD_MAGFIELD=1
done

# # MC, 2018UL
cmsDriver.py mc_2018UL --mc --eventcontent NANOAODSIM --datatier NANOAODSIM --fileout file:nano.root --conditions 150X_mc2018_realistic_v1 --step NANO --filein file:inMINIAOD.root --era Run2_2018,run2_nanoAOD_106Xv2 --no_exec -n -1 --nThreads 2

# # # # Data, 2018UL
cmsDriver.py data_2018UL --data --eventcontent NANOAOD --datatier NANOAOD --fileout file:nano.root --conditions 150X_dataRun2_v1 --step NANO --filein file:inMINIAOD.root --era Run2_2018,run2_nanoAOD_106Xv2 --no_exec -n -1 --nThreads 2

# # # MC, 2017UL
# cmsDriver.py mc_2017UL --mc --eventcontent NANOAODSIM --datatier NANOAODSIM --fileout file:nano.root --conditions 150X_mc2017_realistic_v1 --step NANO --filein file:inMINIAOD.root --era Run2_2017,run2_nanoAOD_106Xv2 --no_exec -n -1 --nThreads 2

# # # # Data, 2017UL
# cmsDriver.py data_2017UL --data --eventcontent NANOAOD --datatier NANOAOD --fileout file:nano.root --conditions 150X_dataRun2_v1 --step NANO --filein file:inMINIAOD.root --era Run2_2017,run2_nanoAOD_106Xv2 --no_exec -n -1 --nThreads 2

# # # # MC, 2016ULpreVFP
# cmsDriver.py mc_2016ULpreVFP --mc --eventcontent NANOAODSIM --datatier NANOAODSIM --fileout file:nano.root --conditions 150X_mcRun2_asymptotic_preVFP_v1 --step NANO --filein file:inMINIAOD.root --era Run2_2016_HIPM,run2_nanoAOD_106Xv2 --no_exec -n -1 --nThreads 2

# # # # Data, 2016ULpreVFP
# cmsDriver.py data_2016ULpreVFP --data --eventcontent NANOAOD --datatier NANOAOD --fileout file:nano.root --conditions 150X_dataRun2_v1 --step NANO --filein file:inMINIAOD.root --era Run2_2016_HIPM,run2_nanoAOD_106Xv2 --no_exec -n -1 --nThreads 2

# # # # MC, 2016ULpostVFP
# cmsDriver.py mc_2016ULpostVFP --mc --eventcontent NANOAODSIM --datatier NANOAODSIM --fileout file:nano.root --conditions 150X_mcRun2_asymptotic_v1 --step NANO --filein file:inMINIAOD.root --era Run2_2016,run2_nanoAOD_106Xv2 --no_exec -n -1 --nThreads 2

# # # # Data, 2016ULpostVFP
# cmsDriver.py data_2016ULpostVFP --data --eventcontent NANOAOD --datatier NANOAOD --fileout file:nano.root --conditions 150X_dataRun2_v1 --step NANO --filein file:inMINIAOD.root --era Run2_2016,run2_nanoAOD_106Xv2 --no_exec -n -1 --nThreads 2

# # ----------------------------------------
# # now for Run 3

# # MC, 2024 (used for all years with v15)
# cmsDriver.py TESTORIG --mc --era Run3_2024 --step NANO --conditions 150X_mcRun3_2024_realistic_v2 --datatier NANOAODSIM --eventcontent NANOAODSIM --fileout file:nano.root --filein file:inMINIAOD.root --no_exec -n -1
# scouting-only slim NANO (no offline objects), see customiseScoutingNanoSlimMC
cmsDriver.py mc_2024 --mc --era Run3_2024 --step NANO:@Scout --customise PhysicsTools/NanoAOD/custom_run3scouting_cff.customiseScoutingNanoSlimMC --conditions 150X_mcRun3_2024_realistic_v2 --datatier NANOAODSIM --eventcontent NANOAODSIM --fileout file:nano.root --filein file:inMINIAOD.root --no_exec -n -1 --nThreads 1 --customise_commands "process.NANOAODSIMoutput.compressionAlgorithm = 'LZ4'\nprocess.NANOAODSIMoutput.compressionLevel = 4\nprocess.NANOAODSIMoutput.autoFlush = cms.untracked.int32(-20000000)"
# LZ4 only for the temporary cmsRun output: nano_postproc.py writes the final file with LZMA:9.
# autoFlush x2 (LZ4 output is ~2x larger than LZMA) keeps the LZMA basket sizes, which nano_postproc.py copies
# --customise_commands=process.load('PhysicsTools.NanoAOD.custom_run3scouting_cff')\n process.nanoScouting_step = cms.Path(process.nanoSequence)\n process.schedule.extend([process.nanoScouting_step])

# # Data, 2022+2022EE
cmsDriver.py data_2022 --data --era Run3,run3_nanoAOD_pre142X --step NANO --conditions 150X_dataRun3_v5 --datatier NANOAOD --eventcontent NANOAOD --fileout file:nano.root --filein file:inMINIAOD.root --no_exec -n -1 --nThreads 2

# # Data, 2023+2023BPix
cmsDriver.py data_2023 --data --era Run3_2023,run3_nanoAOD_pre142X --step NANO --conditions 150X_dataRun3_v5 --datatier NANOAOD --eventcontent NANOAOD --fileout file:nano.root --filein file:inMINIAOD.root --no_exec -n -1 --nThreads 2

# # Data, 2024
cmsDriver.py data_2024 --data --era Run3_2024 --step NANO --conditions 150X_dataRun3_v2 --datatier NANOAOD --eventcontent NANOAOD --fileout file:nano.root --filein file:inMINIAOD.root --no_exec -n -1 --nThreads 2

# # Data, 2025
cmsDriver.py data_2025 --data --era Run3_2025 --step NANO --conditions 150X_dataRun3_Prompt_v1 --datatier NANOAOD --eventcontent NANOAOD --fileout file:nano.root --filein file:inMINIAOD.root --no_exec -n -1 --nThreads 2

# ----------------------------------------
# now apply some customizations
# for cfg in $(ls mc*UL*.py); do
#     echo "Skimming genParticles in ${cfg}"
#     sed -i -e 's@# Customisation from command line@# Customisation from command line\nprocess.genParticleTable.cut = cms.string("(statusFlags.isFirstCopy() || statusFlags.isLastCopy()) \&\& (abs(pdgId) == 1 || abs(pdgId) == 2 || abs(pdgId) == 3 || abs(pdgId) == 4 || abs(pdgId) == 5 || abs(pdgId) == 6 || abs(pdgId) == 11 || abs(pdgId) == 13 || abs(pdgId) == 15 || abs(pdgId) == 24 || abs(pdgId) == 23 || abs(pdgId) == 25)")\n@' ${cfg}
# done

# append the following two lines to all configs
# from TopQuarkAnalysis.BFragmentationAnalyzer.customizeAddAll import customizeAddWeights
# customizeAddWeights(process, addClassicBFragAndDecay=True, addMLBfrag=True, addMLHdamp=True, addMLNNLO=True)
# NOTE: each "sed /a" inserts directly after the marker, so the last sed ends up first in the config
for cfg in $(ls mc_*.py); do
    if [[ ${cfg} == *2024* ]]; then
        echo "--- Scheduling the TOP weight tasks in the scouting-only config ${cfg}"
        sed -i -e '/# Customisation from command line/a process.scoutingSlimGenTask.add(process.TOPBFragTask, process.TOPCFragTask, process.TOPMLTask)\n' ${cfg}
        # cmsDriver sets False for NANO (reads all input products at once); the slim config reads few products, so True is faster
        sed -i -e 's/delayReadingEventProducts = cms.untracked.bool(False)/delayReadingEventProducts = cms.untracked.bool(True)/' ${cfg}
    fi
    echo "--- Adding B fragmentation and TOP ML weight customizations to ${cfg}"
    sed -i -e '/# Customisation from command line/a from TopQuarkAnalysis.BFragmentationAnalyzer.customizeAddAll import customizeAddWeights\ncustomizeAddWeights(process, addClassicBFragAndDecay=True, addClassicCFragAndDecay=True, addMLBfrag=True, addMLHdamp=True, addMLNNLO=True)\n' ${cfg}
    if [[ ${cfg} != *2024* ]]; then
        echo "--- Adding AK15 jets to ${cfg}"
        sed -i -e '/# Customisation from command line/a from NanoTuples.NanoTuples.nanoTuples_cff import nanoTuples_withAK15\nnanoTuples_withAK15(process)\n' ${cfg}
    fi
done

for cfg in $(ls data_*.py); do
    echo "--- Adding AK15 jets to ${cfg}"
    sed -i -e '/# Customisation from command line/a from NanoTuples.NanoTuples.nanoTuples_cff import nanoTuples_withAK15\nnanoTuples_withAK15(process)\n' ${cfg}
    # if 202 in cfg; then
    # if [[ ${cfg} == *2024* ]]; then
    #     echo "--- Adding scouting info to ${cfg}"
    #     sed -i -e '/# Customisation from command line/a process.load("PhysicsTools.NanoAOD.custom_run3scouting_cff")\nprocess.nanoScouting_step = cms.Path(process.nanoSequence)\nprocess.schedule.extend([process.nanoScouting_step])\n' ${cfg}
    # fi
    if [[ ${DDD_MAGFIELD} == 1 && ${cfg} == *2023* ]]; then
        echo "--- Replacing the dd4hep magnetic field ESProducer with the DDD one in ${cfg}"
        sed -i -e '/# Customisation from command line/a process.VolumeBasedMagneticFieldESProducer = cms.ESProducer("VolumeBasedMagneticFieldESProducerFromDB",\n    label = cms.untracked.string(""),\n    debugBuilder = cms.untracked.bool(False),\n    valueOverride = cms.int32(-1))\n' ${cfg}
    fi
done

# ----------------------------------------

# in case, for testing 2024
# process.source.fileNames = cms.untracked.vstring(
#     '/store/mc/RunIII2024Summer24MiniAODv6/TTtoLNu2Q_TuneCP5_13p6TeV_powheg-pythia8/MINIAODSIM/150X_mcRun3_2024_realistic_v2-v2/2810003/7fe77f65-f0aa-47f6-a04b-25ba43dd6737.root',
# )

# process.maxEvents.input = 1000

# # dump configuration to file dump.py
# with open('dump.py', 'w') as f:
#     f.write(process.dumpPython())
