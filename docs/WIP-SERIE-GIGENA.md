# Andrew-Gigena-Serie: qcom,sm8150-camss (WIP, Stand 2026-11)

Die SM8150-Kamera wird **nicht von Grund auf neu** gebaut: Es gibt eine aktive
**Out-of-Tree-Patchserie v1–v3 (November 2026)** von Andrew Gigena. Dieses Repo
soll die Arbeit **aufnehmen und ergänzen**, statt zu duplizieren.

## Serien-Basisdaten
- v3, `[PATCH v3 0/7]`, Message-Id:
  `20261106-sm8150-v7.4-rc1-camss-v3-0-0103e8a0bbcd@andrewgigena.dev`
- Quellen:
  - https://patchew.org/linux/20261106-sm8150-v7.4-rc1-camss-v3-0-0103e8a0bbcd@andrewgigena.dev/
  - https://wiki.nura.eco/wiki/Qualcomm_Snapdragon_855_(SM8150)
  - https://gitlab.nura.eco/anasrullayev/linux/-/merge_requests/1/commits

## Geplante Serien-Inhalte (v3 0/7)
- `qcom-cci`- und `qcom,sm8150-camss`-DT-Bindings (dediziertes Schema, **getrennt von
  SM8250** bzgl. Register-Layout, Clock-Tree, Power-Domains)
- `qcom,sm8150-csi2-phy`-Bindings + D-PHY-Unterstützung
- VFE-lite-Clock-Prefix-Matching
- camss-platform-data (`CAMSS_8150`)
- `sm8150.dtsi`-Knoten

## Hardware-Rahmendaten (aus Serie/Wiki)
- Blöcke: 4× CSIPHY, 4× CSID (2 full, 2 lite), 2× VFE, 2× VFE-Lite
- Wiederverwendung: CSIPHY 3-Phase (SC8280XP-Lane-Layout), Gen2-CSID, VFE-17x-Codepfad
- Ressourcen: 12 reg/IRQ-Regionen (csiphy0–3, vfe0/1, csid0/1, vfe_lite0/1, csid_lite0/1),
  3 Power-Domains (ife0, ife1, top), 8 IOMMU-Streams, 4 Interconnect-Pfade
- CCI (I²C): cci0@0xac4a000 (GPIO 17–20), cci1@0xac4b000 (GPIO 31–34), `qcom,sm8150-cci`

## Abgleich mit diesem Repo
- `patches/0001-…` hier = **fliegender, kompilierbarer Start** (Platzhalter-Ressourcen).
- Sobald die Serie in einem Referenz-Zweig (Nura/GitLab MR 1) verfügbar ist:
  M2/M3 (Ressourcentabellen, sm8150.dtsi, Bindings) **durch die Serie ersetzen** und
  hier nur noch die Board-Etage (Raphael-Sensoren auf CCI0/CCI1, Regulatoren) ergänzen.
- Stand 2026-12: per Board-Verdrahtung **noch offen** (CSI-Ports, Regulatoren, Sensor-Nodes,
  CCI-Bus-Enablement) → das ist unsere Aufgabe.

## TODO
- [ ] Mbox/Patches der v3-Serie beschaffen (patchew/patchwork, evtl. via Nura-GitLab-MR 1)
- [ ] Basis-Tag wählen (v7.4-rc1 gem. Serienbetreff vs. laufendes System 7.2.0)
- [ ] Raphael-Board-Overlay (dieses Repo: dts/) auf der Serie aufsetzen