#!/bin/bash -x
# CRAB job script for the scouting NanoAOD + AK15 recipe: get the AK15 GloParT model, then run cmsRun (no skim)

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

cmsRun -j FrameworkJobReport.xml PSet.py
