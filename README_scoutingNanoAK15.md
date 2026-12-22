# Scouting NanoAOD with AK15 jets (CMSSW_15_0_17, 2024)

This recipe makes the central Run 3 scouting NanoAOD (`NANO:@ScoutFromMini`) from 2024 MiniAOD,
with these additions only:

| Collection | Data | MC | Content |
|---|---|---|---|
| `ScoutingFatPFJet15Recluster` | yes | yes | AK15 jets clustered from scouting PF candidates, pT > 150 GeV: 4-vector, area, energy fractions, multiplicities, soft-drop mass, N2/N3, tau1-tau4, HLT AK15 GlobalParT (15 classes + 4 mass corrections), AK8 ParticleNet (Hbb/Hcc/Hqq/QCD) and ParticleNet mass regression |
| `ScoutingFatPFJet15Recluster_genJetAK15Idx` | - | yes | index of the matched `GenJetAK15` (dR < 1.5), -1 if no match |
| `GenJetAK15`, `GenSubJetAK15` | - | yes | AK15 gen jets and soft-drop gen subjets from visible gen particles, pT > 100 GeV |
| standard NanoAODv15 gen tables | - | optional | `GenPart`, `GenJet`, `GenJetAK8`, `SubGenJetAK8`, gen-jet flavour, `GenDressedLepton`, `GenMET`, `FiducialMET`, `HTXS`, `genTtbarId`, `genWeight`, LHE and PS weights, `Generator` (with `addScoutingGenTablesMC`) |

All other branches are identical to the central scouting NanoAOD of CMSSW_15_0_17.
The central event filter (`skipEventsWithoutScouting`) is not changed.

## Setup

```bash
cmsrel CMSSW_15_0_17
cd CMSSW_15_0_17/src
cmsenv
git cms-merge-topic SWuchterl:dev/CMSSW_15_0_17_scoutingNanoAK15

# the HLT AK15 GlobalParT model is not in cms-data: get it from a fixed commit
D=$CMSSW_BASE/src/RecoBTag/Combined/data/HLT/GlobalParticleTransformerAK15/V00
U=https://github.com/SWuchterl/RecoBTag-Combined-data/raw/22dabb3637c0a40c2a3c8dd1ac83a4cae97008ae/HLT/GlobalParticleTransformerAK15/V00_bestEpoch
mkdir -p $D
wget $U/model_ak15_2024.onnx -O $D/model_ak15_2024.onnx
wget $U/preprocess.json -O $D/preprocess.json
sha256sum $D/*   # a37a60cd... model_ak15_2024.onnx, b52c953e... preprocess.json

scram b -j8
git clone -b dev/CMSSW_15_0_17_scoutingNanoAK15 https://github.com/SWuchterl/nano-configs.git
cd nano-configs
```

## Make the configurations

```bash
./generateScoutingNanoAK15Configs.sh
```

This writes `mc_2024_scoutingNanoAK15_NANO.py` (with the standard gen tables) and
`data_2024_scoutingNanoAK15_NANO.py`. The cmsDriver commands are in the script, for example for MC:

```bash
cmsDriver.py mc_2024_scoutingNanoAK15 --mc --era Run3_2024 --step NANO:@ScoutFromMini \
    --customise PhysicsTools/NanoAOD/custom_run3scouting_cff.addScoutingGenTablesMC \
    --conditions 150X_mcRun3_2024_realistic_v2 --datatier NANOAODSIM --eventcontent NANOAODSIM \
    --fileout file:nano.root --filein file:inMINIAOD.root --no_exec -n -1 --nThreads 1
```

Remove the `--customise` line to get only the AK15 gen jets, without the standard gen tables.
For data, use the `ScoutingPFMonitor` MiniAOD datasets.

## Local test

Set `process.source.fileNames` and `process.maxEvents.input` at the end of the configuration, then:

```bash
cmsRun mc_2024_scoutingNanoAK15_NANO.py
```

## CRAB

Each job must download the AK15 model, because it is not in the release. `exe_scoutingNanoAK15.sh`
does this (fixed commit, checksum check, retries) and then runs `cmsRun`. With `crab.py` of this repository:

```bash
python3 crab.py -p mc_2024_scoutingNanoAK15_NANO.py -i mc/<your_list>.conf -e exe_scoutingNanoAK15.sh \
    --site <T2_site> -o /store/user/$USER/<dir> -t <tag> -s FileBased -n 4 \
    --num-cores 1 --max-memory 2500 --no-publication --dryrun
```

Remove `--dryrun` to submit. Do not ship the model with `--input-files`: it makes the sandbox too large.

## Notes

- Measured on 100 events (TT MC and 2024D data): +2 % output size for the AK15 tables, +7 % more for the
  standard gen tables. Peak RSS was about 1.9 GB with 1 thread. In a production with a similar content
  (1 thread), 90 % of the jobs used less than 2.3 GB.
- The AK8 ParticleNet models are applied to AK15 jets. They are not trained on AK15 jets: check them before use.
  On TT MC, also the central AK8 ParticleNet Hbb score is high (mean 0.88); check the MC/data agreement.
- The AK15 GlobalParT model is trained for 2024. The recipe is tested only for 2024 data and MC.
- `genJetAK15Idx` always points into `GenJetAK15` (both use pT > 100 GeV).
