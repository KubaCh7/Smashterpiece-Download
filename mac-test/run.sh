#!/bin/bash
mkdir -p out; OUT="$PWD/out"
{
sw_vers; sysctl -n machdep.cpu.brand_string hw.memsize; df -h /; system_profiler SPDisplaysDataType
/usr/bin/pgrep -q oahd || softwareupdate --install-rosetta --agree-to-license
arch -x86_64 /usr/bin/true && echo "rosetta ok"

brew tap gcenx/wine
brew install --cask --no-quarantine gcenx/wine/game-porting-toolkit || brew install --cask gcenx/wine/game-porting-toolkit
if ! ls -d /Applications/Game*Porting*.app; then
	gh release view -R Gcenx/game-porting-toolkit --json assets,tagName
fi
WINE="$(find /Applications/Game*Porting*.app -name wine64 -type f | head -1)"
xattr -dr com.apple.quarantine /Applications/Game*Porting*.app
echo "wine: $WINE"; "$WINE" --version

curl -sL -o game.zip https://github.com/KubaCh7/Smashterpiece-Download/releases/download/v0.1.1/Smashterpiece-0.1.1-Win64.zip
shasum -a 256 game.zip; unzip -q game.zip; rm game.zip
export WINEPREFIX="$PWD/prefix" WINEESYNC=1
EXE="$PWD/Smashterpiece/Smashterpiece/Binaries/Win64/Smashterpiece-Win64-Shipping.exe"
"$WINE" wineboot -u; "$WINE" winecfg -v win10

try() { # name, seconds, args...
	local name=$1 secs=$2; shift 2
	echo "=== $name: $*"
	"$WINE" "$EXE" "$@" > "$OUT/$name.log" 2>&1 &
	local pid=$!
	for i in $(seq 1 "$secs"); do
		sleep 1
		if [ $((i % 30)) = 0 ]; then screencapture -x "$OUT/${name}_$i.png"; fi
		kill -0 $pid 2>/dev/null || { wait $pid; echo "$name: exited after $i s, code $?"; break; }
	done
	kill -0 $pid 2>/dev/null && { echo "$name: still running after $secs s"; ps aux | grep -i smasht | grep -v grep | head -3; }
	"${WINE%64}server" -k 2>/dev/null || "$(dirname "$WINE")/wineserver" -k; sleep 3
	tail -c 2500 "$OUT/$name.log"
}
try nullrhi 90 -nullrhi -nosound -unattended -log
try dx12 240 -windowed -ResX=1280 -ResY=720 -nosound
try dx11 240 -dx11 -windowed -ResX=1280 -ResY=720 -nosound
find prefix -path '*Smashterpiece*' -type f | head -50
find prefix -path '*Smashterpiece*/Saved*' -type d -maxdepth 9 | head
S="$(find prefix -type d -path '*AppData/Local/Smashterpiece' | head -1)"; [ -n "$S" ] && cp -R "$S" "$OUT/Saved"
} 2>&1 | tee "$OUT/run.txt"
