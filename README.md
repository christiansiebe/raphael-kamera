# sm8150-camss-port

Port des Qualcomm-Kamera-ISP-Treibers (`camss`) für den **SM8150 (Snapdragon 855)** auf mainline
Linux. Zielgerät: **Xiaomi Mi 9T Pro / Redmi K20 Pro (raphael)**, aktuell als Linux-Phone
(Debian 13, phosh, Kernel `7.2.0-sm8150-…`) — ohne funktionierende eingebaute Kamera.

> **Ehrliche Einordnung:** Upstream-CAMSS kennt kein `qcom,sm8150-camss`. Dieser Port schreibt den
> Treiber dafür (Ressourcentabellen + DT + Sensortreiber + libcamera). Das ist **Kernel-Engineering
> über Wochen**, kein „ein Build". Dieses Repo ist der saubere, nachvollziehbare Arbeitsrahmen:
> Patche pro Etappe, Verifikation in GitHub-CI, Dokumentation.

## Quellen
- **Downstream (Struktur/Wissen):** CAMX in `LineageOS/android_kernel_xiaomi_sm8150` (lineage-23.2),
  `drivers/media/platform/msm/camera/`, Ressourcen-Karte in `arch/arm64/boot/dts/qcom/sm8150-camera.dtsi`,
  Raphael-Overlay-Basis `sm8150-xiaomi.dts` → `xiaomi/base/sm8150.dtsi`.
- **Upstream-Basis:** `drivers/media/platform/qcom/camss/` (torvalds/linux).
- **Recherche:** `docs/RESEARCH-DOWNSTREAM-KERNEL.md`

## Status
| Etappe | Stand |
|---|---|
| Recherche Downstream/Upstream | ✅ abgeschlossen (s. docs/) |
| M1: CI baut `camss.ko` mit `qcom,sm8150-camss` | 🚧 dieses Repo (Patch 0001) |
| M2: Ressourcentabellen sm8150 (aus Downstream-DT + isp_hw_mgr) | ❌ |
| M3: DT-Overlay Raphael (CSIPHY/CCI/ISP + Sensoren) | ❌ |
| M4: Sensortreiber IMX582 (Basis imx576) | ❌ |
| M5: libcamera/HAL + Live-Preview auf dem Handy | ❌ |

## CI
Workflow `.github/workflows/build-camss.yml`:
- Kernel-Tag via Input `kernel_tag` (Default `v7.2`) von kernel.org holen
- Patches aus `patches/` anwenden
- Cross-Build (`aarch64-linux-gnu`) von `drivers/media/platform/qcom/camss/camss.ko`
- Artefakt `camss.ko` hochladen + `modinfo`-Ausgabe als Log

Lokal (nur zum Skript-Test; **nie auf dem Odroid kompilieren**):
```
./scripts/fetch-linux.sh
./scripts/cross-build-camss.sh
```

## Patch-Serie
`patches/0001-camss-add-sm8150-compatible.patch` — fügt `CAMSS_8150`-Enumwert +
`sm8150_resources` (Startwert = sm6150-Tabelle, `TODO sm8150-Echtdaten`) + `qcom,sm8150-camss`-compatible
hinzu. Kompilierbarer, nachvollziehbarer Ausgangspunkt; Anbinden erst mit korrektem DT + Ressourcen.

## Roadmap
s. `TODO.md` (Etappen mit Abnahmekriterien, pro Etappe ein CI-grüner Patch).