#!/bin/bash -x

JOBINDEX=${1##*=} # hard coded by crab
NEVENTS=${2##*=}  # ordered by crab.py script
NTHREAD=${3##*=}  # ordered by crab.py script
NAME=${4##*=}     # ordered by crab.py script

WORKDIR=$(pwd)
# only the models the scouting-only slim config (mc_2024_NANO.py) needs; all other models are in the sandbox
mkdir -p ${CMSSW_BASE}/src/RecoBTag/Combined/data/HLT/GlobalParticleTransformerAK15/V00/
wget https://github.com/SWuchterl/RecoBTag-Combined-data/raw/22dabb3637c0a40c2a3c8dd1ac83a4cae97008ae/HLT/GlobalParticleTransformerAK15/V00_bestEpoch/model_ak15_2024.onnx -O ${CMSSW_BASE}/src/RecoBTag/Combined/data/HLT/GlobalParticleTransformerAK15/V00/model_ak15_2024.onnx --tries=0 --retry-connrefused --wait=30
wget https://github.com/SWuchterl/RecoBTag-Combined-data/raw/22dabb3637c0a40c2a3c8dd1ac83a4cae97008ae/HLT/GlobalParticleTransformerAK15/V00_bestEpoch/preprocess.json -O ${CMSSW_BASE}/src/RecoBTag/Combined/data/HLT/GlobalParticleTransformerAK15/V00/preprocess.json --tries=0 --retry-connrefused --wait=30

# 1) run the actual nanoAOD step first
cmsRun -j FrameworkJobReport.xml PSet.py

# outputfile is called nano.root
# rename it
mv nano.root orig_nano.root

# 2) postprocessing with nano_postproc.py

# run the postprocessor with the final selection
nano_postproc.py . orig_nano.root -s _keepdrop --bi $WORKDIR/inputs/keep_and_drop.txt

# now merge the output files into one final nanoAOD file to reduce size
haddnano.py final.root orig_nano_keepdrop.root

# now name the new one nano.root
mv final.root nano.root

# that one should be copied now by crab