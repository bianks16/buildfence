import Foundation

// MARK: - Panels per run, or pickets-with-even-gaps per section

struct PanelPicketResult {
    var sectionType: SectionType
    var perSection: Int          // pickets in one section (1 for panel style)
    var totalUnits: Int          // panels (== sections) or total pickets across the run
    var actualGap: Double        // recomputed even gap (meters) for pickets
}

enum PanelPicketEngine {

    /// Compute the count of panels (one per bay) or pickets (with an even gap).
    static func compute(sectionType: SectionType,
                        sectionCount: Int,
                        sectionWidth: Double,
                        picketWidth: Double,
                        gap: Double) -> PanelPicketResult {

        let sections = max(0, sectionCount)

        if sectionType == .panel {
            return PanelPicketResult(sectionType: .panel,
                                     perSection: 1,
                                     totalUnits: sections,
                                     actualGap: 0)
        }

        // Picket style: fit as many (picket + gap) as possible, then redistribute
        // the leftover so the gap is even and the bay has no awkward edge slot.
        let pw = max(0.01, picketWidth)
        let g = max(0.0, gap)
        let pitch = pw + g
        let width = max(pw, sectionWidth)

        // n pickets need n*pw + (n-1)*g  ≤ width  (gaps only between pickets)
        // Approximate with pitch, then back out the exact even gap.
        var n = Int(((width + g) / pitch).rounded(.down))
        n = max(1, n)
        let totalPicketWidth = Double(n) * pw
        let gapsCount = max(1, n - 1)
        let evenGap = n > 1 ? (width - totalPicketWidth) / Double(gapsCount) : 0

        return PanelPicketResult(sectionType: .picket,
                                 perSection: n,
                                 totalUnits: n * sections,
                                 actualGap: max(0, evenGap))
    }
}
