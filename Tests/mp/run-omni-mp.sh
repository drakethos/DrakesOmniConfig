#!/usr/bin/env bash
# Player 1 (drakeMP) runs DrakesOmniConfig-Server against the dedicated test server, with a real Player 2 on the other PC.
# Run inside one queue turn. Adds the OmniConfig client to drakeMP for the run and removes it again afterwards.
set -u
SRC="${1:?usage: run-omni-mp.sh <folder with DrakesOmniConfig.dll + YamlDotNet.dll>}"
RUNNER="$HOME/Modding/Vahleim/Mod/DrakesWorkshop/DrakesTestLab/tools/run_testlab_suites.py"
BEP="$HOME/.local/share/com.kesomannen.gale/valheim/profiles/drakeMP/BepInEx"
SUITE="$HOME/Modding/Vahleim/Mod/DrakesOmniConfig/Tests/suites/DrakesOmniConfig-Server"
OUT="$(cd "$(dirname "$0")" && pwd)/results"; mkdir -p "$OUT"
PLUG="$BEP/plugins/DrakeMods-DrakesOmniConfig"
[ -e "$PLUG" ] && { echo "drakeMP already has $PLUG; not touching it"; exit 1; }
mkdir -p "$PLUG" && cp "$SRC/DrakesOmniConfig.dll" "$SRC/YamlDotNet.dll" "$PLUG/"
rm -rf "$BEP/config/DrakesTestLab/suites/DrakesOmniConfig-Server"; cp -r "$SUITE" "$BEP/config/DrakesTestLab/suites/"
# the server keeps a closed session's PlayFab socket ~2 min; the previous queue entry may have just left it
sleep 150
python3 "$RUNNER" --profile drakeMP --suites DrakesOmniConfig-Server --timeout-sec 1800 > "$OUT/server.txt" 2>&1; rc=$?
echo "exit $rc" >> "$OUT/server.txt"
cp "$BEP/LogOutput.log" "$OUT/server-LogOutput.log"; cp "$BEP/config/DrakesTestLab/results/latest.json" "$OUT/server-results.json" 2>/dev/null
rm -rf "$PLUG" "$BEP/config/DrakesTestLab/suites/DrakesOmniConfig-Server"
exit $rc
