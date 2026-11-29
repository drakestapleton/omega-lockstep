#!/bin/sh
set -eu

cd "$(dirname "$0")/.."
OMC="${OMC:-$HOME/.local/bin/omc}"
[ -x "$OMC" ] || { echo "error: omc not found at $OMC" >&2; exit 2; }

mkdir -p bin
UNITS="om/sha2.om om/ls_state.om om/ls_fmt.om om/ls_refinery.om om/ls_sim.om om/ls_main.om"

{ printf 'target a64macos\nom2\n'; cat $UNITS; } | "$OMC" > bin/omega-lockstep-macos.tmp
chmod +x bin/omega-lockstep-macos.tmp
codesign --force --sign - bin/omega-lockstep-macos.tmp 2>/dev/null || true
mv -f bin/omega-lockstep-macos.tmp bin/omega-lockstep-macos

{ printf 'om2\n'; cat $UNITS; } | "$OMC" > bin/omega-lockstep-linux-arm64.tmp
chmod +x bin/omega-lockstep-linux-arm64.tmp
mv -f bin/omega-lockstep-linux-arm64.tmp bin/omega-lockstep-linux-arm64

{ printf 'target x86linux\nom2\n'; cat $UNITS; } | "$OMC" > bin/omega-lockstep-linux-x86_64.tmp
chmod +x bin/omega-lockstep-linux-x86_64.tmp
mv -f bin/omega-lockstep-linux-x86_64.tmp bin/omega-lockstep-linux-x86_64

echo "Built pure seeded OM-2 omega-lockstep binaries:"
for b in bin/omega-lockstep-macos bin/omega-lockstep-linux-arm64 bin/omega-lockstep-linux-x86_64; do
  sz=$(wc -c < "$b" | tr -d ' ')
  sha=$(shasum -a 256 "$b" | awk '{print $1}')
  kind=$(file -b "$b")
  printf "  %-34s %7s bytes  sha256=%s  (%s)\n" "$b" "$sz" "$sha" "$kind"
done
