# Roadmap / TODO — sm8150-camss-port

Regel: **Eine Etappe = ein Patch = CI-grün.** Keine Etappe verlassen, bevor ihr Abnahmekriterium
in der CI (Build/Test) belegt ist. Kein Flashen/Modprobe auf dem Handy ohne eigenen Sicherheitsnachweis.

## M1 — Build-Kette mit sm8150-compatible ✅ (grün 2026-12-23, Commit 94a262c)
- [x] Patch 0001: `CAMSS_8150`-Enum, `sm8150_resources` (Start = sm6150, TODO), `qcom,sm8150-camss`-compatible
- [x] GitHub-CI baut das camss-Modul (arm64) aus mainline-Tag `v7.2` (CI-Run → **success**)
- [ ] `modinfo`-`vermagic`-Abgleich mit dem laufenden Ziel-Kernel (7.2.0-sm8150) — Artefakt liegt als `camss-module`-Artifact vor
**Abnahme:** CI grün ✅, Artefakt `camss-module` (qcom-camss.ko, 1,95 MB), Inspect-Schritt zeigt `MODULE: …qcom-camss.ko`
**Hinweise:** Modul heißt in v7.2 `qcom-camss.ko`; voller Kernel-Build nötig (Module.symvers für Modpost); ccache eingebaut

## M2 — SM8150-Ressourcentabellen (echte Werte) 🚧 CI-Lauf anstehend
- [x] `csiphy_res_sm8150`, `csid_res_sm8150`, `vfe_res_sm8150`, `icc_res_sm8150`
      — aus Gigena v3 übernommen (`docs/gigena-v3/serie-sm8150-camss-v3.mbox`, Patches 3+4);
      4×CSIPHY, 4×CSID, 4×VFE-170, ICC; Referenz-Ops: `csiphy_ops_3ph_1_0`,
      `csid_ops_gen2`, `vfe_ops_170` (alle in v7.2 vorhanden)
- [x] `camss_resources.version = CAMSS_8150` eigenständig (Platzhalter/sm6150-Alias ersetzt)
- [x] `CAMSS_8150`-Enum (camss.h) + `case CAMSS_8150` in csiphy (Is-Gen2, Lane-Regs)
- [x] `0002` VFE-Lite-Clock-Match-by-name (Gigena Patch 3, SM8150-Runtime-Voraussetzung)
- [x] `git apply` 0001+0002 auf frischem v7.2-Pristine verifiziert
- [x] `clock-xlate`/ICC-Pfade: aus Gigena-Diff uebernommen
- [ ] CI grün mit echten Tabellen
**Abnahme:** Diff zeigt echte Ops/Regs; Build grün (CI-Lauf prueft)

## M3 — Device-Tree-Overlay Raphael
- [ ] Basis: `sm8150.dtsi`-Architektur (SMMU/CPAS/IRQ-Nodes) + `qcom,sm8150-camss`-Node
- [ ] Sensor-Knoten auf CCI0/CCI1 (Modelle/I²C/Power aus Geräte-DTSI — noch zu beschaffen, siehe docs)
- [ ] Overlay als `.dtso` in CI mit `DTC` bauen
**Abnahme:** `dtbs_check`/`dtc` fehlerfrei, `dtbs`-Artefakt enthält Kamera-Flags

## M4 — Sensortreiber (IMX582 Haupt)
- [ ] `drivers/media/i2c/imx582.c` auf Basis `imx576.c` (Register/Streaming vom Downstream-CAMX-Datenblatt ableiten)
- [ ] Bindings (`nxp,imx582` od. `sony,imx582`) + Kconfig/Makefile
- [ ] 48 MP-Mode-Logik + DPC/AnalogGain grob
**Abnahme:** Modul baut; mit geladener Virt-Kamera/Simulator treiber-seitiges Register-Handshake testbar

## M5 — Userspace / Live-Preview (Handy)
- [ ] libcamera-Pipeline über camss-`/dev/video*` + OpenMax/ISP-Format
- [ ] Kamera-App (snapshot/megapixels) zeigt Livebild
- [ ] Funktionsnachweis auf dem Handy: `modprobe camss`, `libcamera-hello` liefert Frame
**Abnahme:** Screenshot/ein echtes aufgenommenes Bild + `v4l2-ctl --list-devices`

## Querverweise
- Recherche: `docs/RESEARCH-DOWNSTREAM-KERNEL.md`
- Referenz-Code (downstream CAMX): siehe README