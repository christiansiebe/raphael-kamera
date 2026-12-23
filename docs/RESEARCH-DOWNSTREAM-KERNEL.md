# Kamera-Port Mi 9T Pro (SM8150/SD855): Downstream-Kernel-Recherche

Stand: 2026-12-23 · Quelle: GitHub/API, read-only · Status: **Recherche begonnen, Port nicht umgesetzt**

## 1. Fazit (Kurz)
Die SD855-Kamera ist im Upstream-Kernel **nicht** unterstützt (`qcom,sm8150-camss` existiert nicht).
Der Downstream-Weg (CAF CAMX) ist strukturell vollständig dokumentierbar, aber nicht 1:1 übertragbar:
Ein Hauptlinien-Port müsste Ressourcentabellen schreiben/durchstechen, DT-Kamera-Knoten neu beschreiben
und für den Hauptsensor (IMX582) einen **nicht existierenden** Mainline-Treiber schreiben.
Das bleibt ein Mehrwochen-Projekt mit Risiko. Siehe offene Punkte §6.

## 2. Downstream-Kernel (identifiziert)
- Repo: `https://github.com/LineageOS/android_kernel_xiaomi_sm8150`
- Branch: `lineage-23.2` (Default), Repo ~1,2 GB, Kernel-Familie msm-4.14 / SM8150 (CAF)
- Geräte-Overlay (Kernel): `arch/arm64/boot/dts/qcom/raphael-sm8150-overlay.dts`
  (nur 29 Z., inkludiert die erical Xiaomi-Overlay-DTSI `xiaomi/overlay/raphael/raphael-sm8150.dtsi`,
  die sich im **Geräte-/Vendor-Repo** befinden muss - nicht im geteilten Kernel; Fundort offen)
- Auf dem Handy installiert: 7.2.0-sm8150 (generic sm8150) und 7.4.0-sm8150+ „Nura" für raphael
  (Headlesss nicht vorhanden; Nura-`build`-Link zeigt auf toten CI-Pfad)

## 3. Kamera-Treiber: Qualcomm CAMX
Pfad: `drivers/media/platform/msm/camera/`
Komponenten: cam_req_mgr (Framework), cam_core, cam_cpas, cam_isp, cam_icp, cam_sensor_module,
cam_smmu, cam_sync, cam_utils, cam_cdm, cam_fd, cam_jpeg, cam_lrme, cam_hyp_intf.
„Sense"-Treiber für konkrete Sensoren stecken **nicht** im Kernel (CAMX ist generisch), sondern im
Vendor-Kamera-HAL (userspace) + DT. → Mainline braucht eigene Sensor-Treiber (siehe §5).

## 4. SM8150-Kamera-Ressourcen (aus `arch/arm64/boot/dts/qcom/sm8150-camera.dtsi`, 1247 Z.)
| Knoten | compatible | Basis-Addr / IRQ |
|---|---|---|
| cam-req-mgr | qcom,cam-req-mgr | - |
| CSIPHY ×4 | qcom,csiphy-v1.1, qcom,csiphy | 0xac65000/66000/67000/68000 · IRQ 477/478/479/448 |
| CCI ×2 | qcom,cci | 0xac4a000/4b000 · IRQ 460/271 (I²C für Sensoren) |
| SMMU | qcom,msm-cam-smmu + cb-Contexts | - |
| CPAS | qcom,cam-cpas | 0xac40000 (+ weitere reg-Blöcke) |
| CDM | qcom,cam-cdm-intf / cam170-cpas-cdm0 | - |
| ISP-Mgr | qcom,cam-isp | (cam_isp_dev.c) |
| ICP | qcom,cam-icp + qcom,cam-a5 | - |
| IPE ×2 | qcom,cam-ipe | - |
| BPS | qcom,cam-bps | - |
| JPEG | qcom,cam-jpeg + cam_jpeg_enc/dma | - |
| FD | qcom,cam-fd | - |
| LRME | qcom,cam-lrme | - |
Clocks: camcc-sm8150 (`CAM_CC_CPHY_RX_CLK_SRC`, `CAM_CC_CCI_0/1_CLK_SRC`, …).

**Bewertung:** Genau diese reg/IRQ/Clock-Daten + die hardcodierten HW-Tabellen in
`drivers/media/platform/msm/camera/cam_isp/cam_isp_dev.c` wären die Quelle, aus der ein
`qcom,sm8150-camss`-compatible + Ressourcentabellen im Hauptlinien-CAMSS entstünden (vgl. sm8250,
gleiche Titan-ISP-Familie). Das ist der eigentliche „Port".

## 5. Sensor-Lage
- Raphael-Kamera (öffentliche Daten): Haupt 48 MP **Sony IMX582**, Ultrawide 13 MP (OV13B/S5K3L6 –
  zu verifizieren), Tele 8 MP (OV8856/OV08D – zu verifizieren), Front-Pop-up 20 MP.
  **NICHT gesichert:** exakte Modell-/I²C-/Power-Pins → braucht die Geräte-DTSI (§6, offen).
- **Mainline-Sensortreiber vorhanden (drivers/media/i2c):** imx355, ov8856, ov08d10, ov13b10, s5k3m5 …
- **IMX582: KEIN Mainline-Treiber** (nur `imx576.c` existiert) → Hauptsensor müsste neu geschrieben
  oder von imx576/imx586 adaptiert werden. **Größter Einzel-Aufwand im Sensorbereich.**

## 6. Offene Punkte / nächste Schritte
1. Raphael-Sensor-DTSI beschaffen (`xiaomi/overlay/raphael/raphael-sm8150.dtsi`; wo? → Geräte-Repo
   `android_device_xiaomi_raphael` oder `android_vendor_*` prüfen) → exakte Sensoren/I²C/Power.
2. `cam_isp_dev.c`-Ressourcen (IFE/BPS/IPE für sm8150) als Port-Grundlage extrahieren.
3. Prüfen: PMOS/GitLab-Fork mit WIP `qcom,sm8150-camss` (existiert derzeit nicht im mainline).
4. Bewerten: IMX582-Treiber bauen (auf Basis imx576/imx586) — eigener Mini-Teilport.
5. libcamera/HAL + Kamera-App im Userspace.

## 7. Phase-2-Ergebnisse (Fortsetzung der Recherche)
- **`qcom,sm8150-camss`/`sm8150-camss` weltweit in keinem öffentlichen Code** (Sourcegraph-Global-
  Suche: **0 Treffer**; grep.app ratelimited, PMOS-GitLab bot-gesperrt). → kein WIP von anderer Seite
  zum Ansetzen.
- **CAMX-ISP-HW-Ressourcen** liegen in `drivers/media/platform/msm/camera/cam_isp/isp_hw_mgr/`
  (cam_isp_dev.c ist nur Framework; die sm8150-IFE/BPS/IPE-Tabellen dort in den hw-mgr-Dateien).
- **raphael-DTBO-Basis** laut DTS-Makefile: `sm8150-xiaomi.dtb` → `arch/arm64/boot/dts/qcom/
  sm8150-xiaomi.dts` inkludiert `xiaomi/base/sm8150.dtsi` (Geräte-Kamerasensor-DTSI liegt in diesem
  Xiaomi-Overlay-Zweig; **im öffentlichen LOS-Kernel nicht als Einzeldatei erreichbar**, die xiaomi/
  Overlay-Dateien werden offenbar beim Build aus einer Vendor-/Overlay-Quelle eingebunden).
  → Fundort offen: z. B. aus XIAOMI-Kernel-Archiv (MiCode/Xiaomi_Kernel_OpenSource, Branch
  `raphael-*` nicht auf Seite 1 der 100er-Liste) oder einem DTB-Dump des laufenden Android-Kernels.
- Exakte Sensor-IDs/I²C bleiben **offen** (Kandidaten lt. HW-Daten: IMX582 48MP Haupt, 13MP-UW
  (S5K3L6/OV13B), 8MP-Tele (OV8856/OV08D10), 20MP Popup-Front) – **Verifizierung ausstehend**.

## 8. Empfehlung / Bauplan (ehrlich)
Port **nicht** als „ein Build" machbar; realistisch: Wochen + gerätespezifische Kernel-Erfahrung
(thema: Ressourcentabellen schreiben + DT neu beschreiben + IMX582-Treiber + libcamera).
Konkrete erste **Bau-Schritte**, die begrenzt sind:
1. LOS-sm8150-Kernel-Quelle + Toolchain aufziehen und **camss.ko** bauen (Beweis, dass die Kette
   steht; bucht aber ohne sm8150-Patch nicht an).
2. Minimalen `qcom,sm8150-camss`-Patch (aus sm8250-Tabellen + DT-Daten) schreiben.
3. IMX582-Treiber-Prototyp (Basis imx576).
Funktionierende Brücke heute: **USB-UVC-Kamera über OTG** (`uvcvideo` vorhanden). Kamera der
eingebauten Sensoren nur über Android (EvoX) oder nach erfolgreichem, langfristigem Port.