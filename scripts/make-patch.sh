#!/usr/bin/env bash
# Regeneriert patches/0001-... aus docs/camss.{c,h} (Upstream-Referenz) durch
# Marker-basierte Einfuegeoperationen und diff -u.
set -euo pipefail
cd "$(dirname "$0")/.."
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT

cp docs/camss.c docs/camss.h "$T/"
# Kette aus Insert-Operationen: (datei, marker, kodiertes-Einfuege-Snippet)
python3 - "$T" <<'PY'
import sys, pathlib
T = sys.argv[1]
def ins(path, marker, block):
    p = pathlib.Path(path)
    s = p.read_text()
    assert marker in s, f'marker fehlt: {marker}'
    s = s.replace(marker, block + marker, 1)
    p.write_text(s)

def rep(path, marker, block):
    p = pathlib.Path(path)
    s = p.read_text()
    assert marker in s, f'marker fehlt: {marker}'
    assert s.count(marker) == 1, f'marker mehrdeutig: {marker!r}'
    s = s.replace(marker, block, 1)
    p.write_text(s)

# 1) camss.h: Enum-Wert CAMSS_8150 nach CAMSS_7280
ins(f"{T}/camss.h", "	CAMSS_7280,\n", "	CAMSS_8150,\n")
# 2) camss.c: sm8150_resources nach sm6150_resources-Block
sm6150_tail = "\t.vfe_num = ARRAY_SIZE(vfe_res_sm6150),\n};\n"
added = """\t.vfe_num = ARRAY_SIZE(vfe_res_sm6150),
};

/*
 * SM8150 (Snapdragon 855) camera ISP (Titan).
 * TODO: real SM8150 tables from downstream sm8150-camera.dtsi
 * (CSIPHY@0xac65000, CCI@0xac4a000, IRQ 477/478/479/448/460/271) and
 * CAMX cam_isp/isp_hw_mgr. SM6150 arrays reused as compile-safe baseline.
 */
static const struct camss_resources sm8150_resources = {
	.version = CAMSS_8150,
	.pd_name = "top",
	.csiphy_res = csiphy_res_sm6150,
	.csid_res = csid_res_sm6150,
	.vfe_res = vfe_res_sm6150,
	.icc_res = icc_res_sm6150,
	.icc_path_num = ARRAY_SIZE(icc_res_sm6150),
	.csiphy_num = ARRAY_SIZE(csiphy_res_sm6150),
	.csid_num = ARRAY_SIZE(csid_res_sm6150),
	.vfe_num = ARRAY_SIZE(vfe_res_sm6150),
};
"""
rep(f"{T}/camss.c", sm6150_tail, added)
# 3) camss.c: compatible im of_device_id
ins(f"{T}/camss.c", '\t{ .compatible = "qcom,sm6150-camss", .data = &sm6150_resources },\n',
    '\t{ .compatible = "qcom,sm8150-camss", .data = &sm8150_resources },\n')
PY

cat > patches/0001-camss-add-sm8150-compatible.patch <<'EOF'
From: OpenHands <openhands@all-hands.dev>
Subject: [PATCH] media: camss: add initial SM8150 (Snapdragon 855) support

Add the qcom,sm8150-camss compatible and an SM8150 resources table as a
buildable baseline for porting the camera ISP (Titan). The resource arrays
are aliased to the SM6150 sibling until the real SM8150 CSIPHY/CSID/VFE/ICC
data is derived from the downstream kernel.

This only compiles/binds with matching DT nodes; full bring-up requires the
follow-up device-tree and sensor patches.

Signed-off-by: OpenHands <openhands@all-hands.dev>
EOF
C="drivers/media/platform/qcom/camss"
diff -u --label "a/$C/camss.c" --label "b/$C/camss.c" "docs/camss.c" "$T/camss.c" >> patches/0001-camss-add-sm8150-compatible.patch || true
diff -u --label "a/$C/camss.h" --label "b/$C/camss.h" "docs/camss.h" "$T/camss.h" >> patches/0001-camss-add-sm8150-compatible.patch || true
echo "Patch geschrieben: $(wc -l < patches/0001-camss-add-sm8150-compatible.patch) Zeilen"