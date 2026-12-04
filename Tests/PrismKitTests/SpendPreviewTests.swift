import XCTest
@testable import PrismKit

final class SpendPreviewTests: XCTestCase {
  private func model(_ micro: Int, _ unit: String) -> ModelEntry {
    ModelEntry(model: "m", priceLabel: "x", priceMicroUSD: micro, priceUnit: unit)
  }

  /// The old label: "$0.05/second per request". Fails if "per request" is added to a second unit.
  func testVideoSecondShowsTotalForPickedDuration() {
    let t = SpendPreview.text(for: model(50_000, "second"), seconds: 15)
    XCTAssertEqual(t, "Est. cost: $0.75 (15 s at $0.05/second; metered after success)")
    XCTAssertFalse(t?.contains("per request") ?? true)
  }

  func testVideoSecondWithoutDurationShowsRateNotPerRequest() {
    let t = SpendPreview.text(for: model(50_000, "second"))
    XCTAssertEqual(t, "Est. cost: $0.05/second (metered after success)")
    XCTAssertFalse(t?.contains("per request") ?? true)
  }

  func testRequestUnitKeepsPerRequest() {
    XCTAssertEqual(
      SpendPreview.text(for: model(40_000, "request")),
      "Est. cost: $0.04 per request (metered after success)")
  }

  func testOtherUnitsNeverSayPerRequest() {
    for u in ["audio minute", "k-characters"] {
      let t = SpendPreview.text(for: model(6_000, u))
      XCTAssertEqual(t, "Est. cost: $0.0060/\(u) (metered after success)")
    }
  }

  func testLabelOnlyEntries() {
    XCTAssertEqual(
      SpendPreview.text(for: ModelEntry(model: "a", priceLabel: "$0.04/image")),
      "Est. cost: $0.04/image (metered after success)")
    XCTAssertEqual(
      SpendPreview.text(for: ModelEntry(model: "a", priceLabel: "$0.04/request")),
      "Est. cost: $0.04 per request (metered after success)")
    XCTAssertEqual(SpendPreview.text(for: ModelEntry(model: "a", priceLabel: "included")), SpendPreview.included)
    XCTAssertNil(SpendPreview.text(for: ModelEntry(model: "a")))
  }

  func testCatalogEntryCarriesUnit() throws {
    let json = """
    {"data":[{"id":"v","display_name":"V","modality":"video","unit_price":{"micro_usd_per_unit":50000,"unit":"second"}}]}
    """
    let list = try JSONDecoder().decode(ControlPlaneModelList.self, from: Data(json.utf8))
    let e = list.data[0].asModelEntry()
    XCTAssertEqual(e.priceUnit, "second")
    XCTAssertEqual(e.priceMicroUSD, 50_000)
    XCTAssertEqual(SpendPreview.text(for: e, seconds: 10), "Est. cost: $0.50 (10 s at $0.05/second; metered after success)")
  }
}
