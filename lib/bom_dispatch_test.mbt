///|
test "BOM autodetection and explicit readers preserve the same import and receipt" {
  let cdx = bom(component("cdx", "1.0.0"), version="1.7")
  let spdx_raw = spdx(spdx_package("SPDXRef-library", "1.0.0"))
  let snapshot = cargo_snapshot()
  for
    (raw, direct) in [
      (cdx, @mtyuejian.read_cyclonedx(cdx, origin="source")),
      (spdx_raw, @mtyuejian.read_spdx(spdx_raw, origin="source")),
    ] {
    let detected = @mtyuejian.read_bom(raw, origin="source")
    assert_eq(detected.source(), raw)
    assert_eq(detected.to_json().stringify(), direct.to_json().stringify())
    assert_eq(
      @mtyuejian.capture_bom(snapshot, detected).to_json().stringify(),
      @mtyuejian.capture_bom(snapshot, direct).to_json().stringify(),
    )
  }
}

///|
test "BOM autodetection rejects conflicting headers and keeps format diagnostics" {
  for
    (raw, expected_code, expected_path) in [
      (
        "{\"bomFormat\":\"CycloneDX\",\"spdxVersion\":\"SPDX-2.3\"}", "ambiguous-bom-format",
        "",
      ),
      ("{}", "ambiguous-bom-format", ""),
      (
        "{\"bomFormat\":\"CycloneDX\",\"bomFormat\":\"CycloneDX\"}", "duplicate-key",
        "/bomFormat",
      ),
      (
        "{\"bomFormat\":\"CycloneDX\",\"specVersion\":\"1.8\"}", "unsupported-bom-version",
        "/specVersion",
      ),
      (
        "{\"spdxVersion\":\"SPDX-2.3\",\"SPDXID\":\"wrong\"}", "invalid-document-id",
        "/SPDXID",
      ),
    ] {
    try @mtyuejian.read_bom(raw) catch {
      @mtyuejian.Invalid(code~, path~, ..) => {
        assert_eq(code, expected_code)
        assert_eq(path, expected_path)
      }
    } noraise {
      _ => fail("Invalid BOM admitted: " + raw)
    }
  }
  let valid = bom(component("recovered", "2.0.0"))
  assert_eq(@mtyuejian.read_bom(valid).source(), valid)
}
