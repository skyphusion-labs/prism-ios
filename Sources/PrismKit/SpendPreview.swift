import Foundation

/// Builds the "Est. cost" line for unit-priced models (image, video, speech, STT, music).
///
/// The unit comes from the plane (`unit_price.unit`). "per request" is said only for the
/// `request` unit. A `second` unit (video, prism-control-plane#150) shows the total for the
/// picked clip length when the screen knows it, else the per-second rate.
public enum SpendPreview {
  public static let included = "Est. cost: included (no unit charge on this plan rate)"

  public static func usd(micro: Int) -> String {
    let usd = Double(micro) / 1_000_000.0
    return usd >= 0.01 ? String(format: "$%.2f", usd) : String(format: "$%.4f", usd)
  }

  public static func text(for model: ModelEntry?, seconds: Int? = nil) -> String? {
    guard let model, let label = model.priceLabel, !label.isEmpty else { return nil }
    if label == "included" { return included }
    let suffix = "metered after success"
    guard let unit = model.priceUnit, let micro = model.priceMicroUSD else {
      // Playground entries carry only the label ("$0.04/image"). Never add "per request".
      if label.hasSuffix("/request") {
        return "Est. cost: \(label.dropLast("/request".count)) per request (\(suffix))"
      }
      return "Est. cost: \(label) (\(suffix))"
    }
    if unit == "request" {
      return "Est. cost: \(usd(micro: micro)) per request (\(suffix))"
    }
    if unit == "second", let seconds, seconds > 0 {
      let (total, overflow) = micro.multipliedReportingOverflow(by: seconds)
      if !overflow {
        return "Est. cost: \(usd(micro: total)) (\(seconds) s at \(usd(micro: micro))/second; \(suffix))"
      }
    }
    return "Est. cost: \(usd(micro: micro))/\(unit) (\(suffix))"
  }
}
