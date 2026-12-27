#!/bin/bash
# run.sh <wine cask>: DirectX 11 through DXMT (D3DMetal refuses the runner's virtual GPU).
mkdir -p out; OUT="$PWD/out"; CASK=$1
{
echo "@@@START"; sw_vers -productVersion
mkdir w
if [ "$CASK" = winecx ]; then
	gh release list -R Gcenx/winecx -L 3; gh release download -R Gcenx/winecx -D w -p "*osx64*.tar.xz" || gh release view -R Gcenx/winecx --json assets --jq '.assets[].name'
else
	T=$(gh release list -R Sikarugir-App/Engines -L 1 --json tagName --jq '.[0].tagName'); gh release view "$T" -R Sikarugir-App/Engines --json assets --jq '.assets[].name'
	E=$(gh release view "$T" -R Sikarugir-App/Engines --json assets --jq '.assets[].name' | grep WS12WineSikarugir | sort -V | tail -1)
	gh release download "$T" -R Sikarugir-App/Engines -D w -p "$E"
	T=$(gh release list -R Sikarugir-App/Wrapper -L 1 --json tagName --jq '.[0].tagName'); gh release view "$T" -R Sikarugir-App/Wrapper --json assets --jq '.assets[].name'
	gh release download "$T" -R Sikarugir-App/Wrapper -D w -p "Template*.tar.xz"
fi
(cd w; for t in *.tar.*; do tar xf "$t"; done; ls)
F="$(find "$PWD/w" -type d -name Frameworks | head -1)"; [ -n "$F" ] && export DYLD_FALLBACK_LIBRARY_PATH="$F:$F/moltenvk:/usr/lib"
APP="$PWD/w"; xattr -dr com.apple.quarantine "$APP"
WINE="$(find "$APP" \( -name wine64 -o -name wine \) -path '*bin*' -type f | head -1)"
echo "wine: $WINE"; "$WINE" --version || exit 0
ROOT="$(dirname "$(dirname "$WINE")")"
gh release view -R 3Shain/dxmt --json tagName,assets --jq '.tagName,(.assets[].name)'
mkdir dxmt; gh release download -R 3Shain/dxmt -D dxmt -p "*.tar.gz"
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
	[ $((i % 20)) = 0 ] && screencapture -x -t jpg "$OUT/shot_$i.jpg"
	kill -0 $pid 2>/dev/null || { wait $pid; echo "exited after $i s, code $?"; break; }
done
ps aux | grep -i smasht | grep -v grep | cut -c1-120
"$(dirname "$WINE")/wineserver" -k; sleep 3
echo "--- text on screen"; swift mac-test/ocr.swift "$OUT"/shot_*.jpg
echo "--- game output"; grep -v "VK_\|fixme" "$OUT/game.log" | tail -n 40
echo "--- dxmt"; tail -n 25 "$OUT"/*d3d11*.log
T="$(find prefix -name 'Drive_*.csv' | head -1)"; [ -n "$T" ] && { echo "--- telemetry"; wc -l "$T"; head -2 "$T"; tail -1 "$T"; }
S="$(find prefix -type d -path '*AppData/Local/Smashterpiece' | head -1)"; [ -n "$S" ] && { find "$S" -type f | head -20; cp -R "$S" "$OUT/Saved"; }
} 2>&1 | tee "$OUT/run.txt"
