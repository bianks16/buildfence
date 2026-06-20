import Foundation

// MARK: - Slope handling: stepped vs raked, with section recompute

struct SlopeResult {
    var method: SlopeMethod
    var totalRise: Double         // meters of vertical climb over the run
    var stepCount: Int            // stepped: number of steps
    var stepHeight: Double        // stepped: vertical step per bay
    var rakedSectionLength: Double // raked: panel length along the incline
    var note: String
}

enum SlopeEngine {

    static func compute(runLength: Double,
                        slopePercent: Double,
                        method: SlopeMethod,
                        sectionCount: Int,
                        spacing: Double,
                        preferredStepHeight: Double) -> SlopeResult {

        let bays = max(1, sectionCount)
        let totalRise = runLength * (slopePercent / 100.0)

        if method == .stepped {
            // Each bay steps down by an equal amount; clamp to the preferred step.
            let stepH = bays > 0 ? totalRise / Double(bays) : 0
            let steps = bays
            let note = slopePercent <= 0
                ? "Level run — no stepping required."
                : String(format: "Each bay steps %.0f mm. Fill the triangular gap under each panel.", stepH * 1000)
            return SlopeResult(method: .stepped,
                               totalRise: totalRise,
                               stepCount: steps,
                               stepHeight: stepH,
                               rakedSectionLength: spacing,
                               note: note)
        } else {
            // Raked: panels follow the slope, so each section is longer than its
            // horizontal span (hypotenuse of spacing & per-bay rise).
            let risePerBay = bays > 0 ? totalRise / Double(bays) : 0
            let raked = (spacing * spacing + risePerBay * risePerBay).squareRoot()
            let note = slopePercent <= 0
                ? "Level run — raking has no effect."
                : String(format: "Panels raked to %.1f%%. Cut sections to %.2f m along the slope.", slopePercent, raked)
            return SlopeResult(method: .raked,
                               totalRise: totalRise,
                               stepCount: 0,
                               stepHeight: preferredStepHeight,
                               rakedSectionLength: raked,
                               note: note)
        }
    }
}
