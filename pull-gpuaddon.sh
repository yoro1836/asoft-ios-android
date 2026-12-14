#!/bin/bash
# iOS 27's GPU plug-in (the Metal add-on laid beside the kernel, HostedAddon) into a debug build's assets (app/src/debug/assets/hosted),
# beside the two kits pull-hosted-kit.sh puts there:
#   bash pull-gpuaddon.sh [path of kernel.kc.gpuaddon]
#   bash pull-gpuaddon.sh --xclipse <path of NativeAdrenoMetal.gpuaddon>
# --xclipse: the Samsung Xclipse plug-in (RADV), from the metal-xclipse artifact of yoro1836/asoft-hosted's xclipse branch, into
# app/src/debug/assets/hosted/xclipse, checked against runtime.json's gpu_addon_xclipse; an Xclipse phone lays that one instead.
# The default is the candidate built on the PC (D:\asoft-android\tmp-oneios-sync\metal\phone-ready\cand0). Its SHA-256 must be the one
# app/src/main/assets/hosted/runtime.json records (gpu_addon) and setup/hosted27.json pins (gpuAddon). The file is gitignored and goes
# into debug builds only: a release does not carry it, it downloads it from the url setup/hosted27.json pins (HostedAddon).
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
OUT=$HERE/app/src/debug/assets/hosted
KEY=gpu_addon
if [ "${1:-}" = --xclipse ]; then
    [ -n "${2:-}" ] || { echo "pull-gpuaddon: --xclipse needs the path of NativeAdrenoMetal.gpuaddon" >&2; exit 2; }
    SRC=$2
    OUT=$OUT/xclipse
    KEY=gpu_addon_xclipse
else
    SRC=${1:-/d/asoft-android/tmp-oneios-sync/metal/phone-ready/cand0/kernel.kc.gpuaddon}
fi
JSON=$HERE/app/src/main/assets/hosted/runtime.json
want=$(python -I -c 'import json,sys; print(json.load(open(sys.argv[1]))[sys.argv[2]]["sha256"])' "$JSON" "$KEY")
got=$(sha256sum "$SRC" | cut -d' ' -f1)
if [ "$want" != "$got" ]; then
    echo "pull-gpuaddon: $SRC is $got, runtime.json ($KEY) records $want" >&2
    exit 1
fi
mkdir -p "$OUT"
cp "$SRC" "$OUT/kernel.kc.gpuaddon"
ls -l "$OUT/kernel.kc.gpuaddon"
echo "$want  kernel.kc.gpuaddon"
