#!/bin/bash
# run.sh <wine cask>: DirectX 11 through DXMT (D3DMetal refuses the runner's virtual GPU).
mkdir -p out; OUT="$PWD/out"; CASK=$1
{
sw_vers -productVersion
brew tap gcenx/wine; ls "$(brew --repo gcenx/wine)/Casks"*
brew install --cask "gcenx/wine/$CASK" 2>&1 | tail -4 
[ -n "$(ls -d /Applications/Wine*.app 2>/dev/null)" ] || brew install --cask "${CASK/wine-/wine@}" 2>&1 | tail -4
APP="$(ls -d /Applications/Wine*.app | head -1)"; xattr -dr com.apple.quarantine "$APP"
WINE="$(find "$APP" \( -name wine64 -o -name wine \) -path '*bin*' -type f | head -1)"
echo "wine: $WINE"; "$WINE" --version || exit 0
ROOT="$(dirname "$(dirname "$WINE")")"
gh release view -R 3Shain/dxmt --json tagName,assets --jq '.tagName,(.assets[].name)'
mkdir dxmt; gh release download -R 3Shain/dxmt -D dxmt
(cd dxmt; for t in *.tar.gz; do mkdir "${t%.tar.gz}" && tar xzf "$t" -C "${t%.tar.gz}"; done; find . -type f | head -40)
D="$(find dxmt -type d -name x86_64-windows | grep -i builtin | head -1)"; [ -n "$D" ] || D="$(find dxmt -type d -name x86_64-windows | head -1)"
cp -v "$D"/*.dll "$ROOT/lib/wine/x86_64-windows/"; cp -v "$(dirname "$D")"/x86_64-unix/* "$ROOT/lib/wine/x86_64-unix/"
curl -sL -o game.zip https://github.com/KubaCh7/Smashterpiece-Download/releases/download/v0.1.1/Smashterpiece-0.1.1-Win64.zip
unzip -q game.zip; rm game.zip
export WINEPREFIX="$PWD/prefix" DXMT_LOG_LEVEL=info DXMT_LOG_PATH="$OUT" WINEDLLOVERRIDES="mscoree,mshtml="
EXE="$PWD/Smashterpiece/Smashterpiece/Binaries/Win64/Smashterpiece-Win64-Shipping.exe"
"$WINE" wineboot -u 2>&1 | tail -3
cp -v "$D"/winemetal.dll "$WINEPREFIX/drive_c/windows/system32/"
"$WINE" "$EXE" -dx11 -windowed -ResX=1280 -ResY=720 -nosound > "$OUT/game.log" 2>&1 &
pid=$!
for i in $(seq 1 360); do
	sleep 1
	[ $((i % 40)) = 0 ] && screencapture -x -t jpg "$OUT/shot_$i.jpg"
	kill -0 $pid 2>/dev/null || { wait $pid; echo "exited after $i s, code $?"; break; }
done
ps aux | grep -i smasht | grep -v grep | cut -c1-120
"$(dirname "$WINE")/wineserver" -k; sleep 3
echo "--- text on screen"; swift mac-test/ocr.swift "$OUT"/shot_*.jpg
echo "--- game output"; tail -c 5000 "$OUT/game.log"
echo "--- dxmt"; tail -n 25 "$OUT"/*d3d11*.log
T="$(find prefix -name 'Drive_*.csv' | head -1)"; [ -n "$T" ] && { echo "--- telemetry"; wc -l "$T"; head -2 "$T"; tail -1 "$T"; }
S="$(find prefix -type d -path '*AppData/Local/Smashterpiece' | head -1)"; [ -n "$S" ] && { find "$S" -type f | head -20; cp -R "$S" "$OUT/Saved"; }
} 2>&1 | tee "$OUT/run.txt"
