#!/bin/bash -x

JOBINDEX=${1##*=} # hard coded by crab
NEVENTS=${2##*=}  # ordered by crab.py script
NTHREAD=${3##*=}  # ordered by crab.py script
NAME=${4##*=}     # ordered by crab.py script

WORKDIR=$(pwd)
# only the models the scouting-only slim config (mc_2024_NANO.py) needs; all other models are in the sandbox
D=${CMSSW_BASE}/src/RecoBTag/Combined/data/HLT/GlobalParticleTransformerAK15/V00
U=https://github.com/SWuchterl/RecoBTag-Combined-data/raw/22dabb3637c0a40c2a3c8dd1ac83a4cae97008ae/HLT/GlobalParticleTransformerAK15/V00_bestEpoch
mkdir -p $D
# download again until the checksum is correct: an incomplete download makes cmsRun fail in the ONNX producer
fetch() {
  for i in 1 2 3 4 5; do
    wget $U/$1 -O $D/$1 --tries=0 --retry-connrefused --wait=30
    echo "$2  $D/$1" | sha256sum -c - && return 0
    sleep 60
  done
  exit 1
}
fetch model_ak15_2024.onnx a37a60cdea050808e7fa181fc23846c9feace78a54d9561e0148686d83ba10e7
fetch preprocess.json b52c953e01820607320282fbff7a6a7a460a127d9264b5432bcc343753687332

# stop at the first failed step, so that CRAB reports the cmsRun exit code and not the later postproc error
set -e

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