#!/usr/bin/env bash
# Lädt die Upstream-Kernel-Quelle des angegebenen Tags und wendet Patches aus patches/ an.
# Nutzung: ./scripts/fetch-linux.sh [v7.2]
set -euo pipefail
cd "$(dirname "$0")/.."
TAG="${1:-v7.2}"
VER="${TAG#v}"

BASE_URL="https://cdn.kernel.org/pub/linux/kernel/v${VER%%.*}.x"
TARBALL="linux-${VER}.tar.xz"

if [ -d linux ]; then
  echo "linux/ existiert bereits - Abbruch (bitte vorher entfernen)."
  exit 2
fi

echo "==> lade ${BASE_URL}/${TARBALL}"
curl -fL -o /tmp/linux-src.tar.xz "${BASE_URL}/${TARBALL}"
echo "==> entpacke"
mkdir linux
tar -xJf /tmp/linux-src.tar.xz -C linux --strip-components=1
rm -f /tmp/linux-src.tar.xz

echo "==> wende Patches an"
for p in patches/*.patch; do
  echo "  -- $p"
  (cd linux && git apply --verbose "../$p")
done
echo "Fertig. Quelle liegt in linux/ (Tag ${TAG})."