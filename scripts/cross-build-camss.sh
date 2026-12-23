#!/usr/bin/env bash
# Cross-Build (arm64) des camss-Moduls gegen die in linux/ liegende Kernel-Quelle.
# Hinweis: Build nur in CI oder auf Nicht-Odroid-Hardware - nie auf dem Odroid.
set -euo pipefail
cd "$(dirname "$0")/.."

if [ ! -d linux ]; then
  echo "linux/ fehlt - erst ./scripts/fetch-linux.sh [TAG] ausführen."
  exit 2
fi

CROSS="${CROSS:-aarch64-linux-gnu-}"
CCACHE_BIN="${CCACHE_BIN:-}"
NCPU="${NCPU:-$(nproc)}"
[ -n "$CCACHE_BIN" ] && { command -v "$CCACHE_BIN" >/dev/null || { echo "fehlt: $CCACHE_BIN"; exit 2; }; }
for tool in "${CROSS}"gcc make; do
  command -v "$tool" >/dev/null || { echo "fehlt: $tool"; exit 2; }
done

# Kbuild mit ccache: CROSS_COMPILE darf einen Kommando-Prefix wie "ccache " enthalten.
MAKE_CROSS="${CCACHE_BIN:+${CCACHE_BIN} }${CROSS}"

cd linux
echo "==> arm64 defconfig"
make ARCH=arm64 CROSS_COMPILE="$MAKE_CROSS" defconfig >/dev/null

echo "==> enable camss + Abhängigkeiten"
./scripts/config \
  --enable MODULES \
  --enable MEDIA_SUPPORT \
  --enable MEDIA_CAMERA_SUPPORT \
  --enable MEDIA_CONTROLLER \
  --enable MEDIA_CONTROLLER_REQUEST_API \
  --enable MEDIA_PLATFORM_SUPPORT \
  --enable MEDIA_PLATFORM_DRIVERS \
  --enable VIDEO_DEV \
  --enable VIDEO_V4L2 \
  --enable V4L2_ASYNC \
  --module VIDEO_QCOM_CAMSS
make ARCH=arm64 CROSS_COMPILE="$MAKE_CROSS" olddefconfig >/dev/null

echo "==> voller Kernel-Build (erzeugt u.a. Module.symvers für Modpost)"
make ARCH=arm64 CROSS_COMPILE="$MAKE_CROSS" -j"$NCPU" > build.log 2>&1 \
  || { echo "FEHLER: Kernel-Build fehlgeschlagen (letzte Zeilen von build.log):"; tail -20 build.log; exit 1; }

MOD=$(ls drivers/media/platform/qcom/camss/*.ko 2>/dev/null | head -1)
[ -n "$MOD" ] && [ -f "$MOD" ] || { echo "FEHLER: kein camss-Modul gebaut"; exit 1; }
echo "OK: $MOD"
file "$MOD"