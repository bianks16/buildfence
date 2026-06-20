import Foundation

// MARK: - Even post distribution with NO short remnant at the end
// This is the heart of Build Fence: given a run length and a desired spacing,
// it splits the line into equal sections so the last bay is never a runt.

struct SpacingResult {
    var postCount: Int
    var actualSpacing: Double
    var positions: [Double]      // distances along the run (meters)
    var sectionCount: Int
    var remnantAvoided: Bool     // true when the even split changed the raw spacing
}

enum SpacingEngine {

    /// Distribute posts evenly so every bay is identical (no leftover stub).
    static func compute(runLength: Double, desiredSpacing: Double) -> SpacingResult {
        let length = max(0.1, runLength)
        let desired = max(0.3, desiredSpacing)

        // Raw number of bays if we used the desired spacing literally.
        let rawBays = length / desired
        // Round to the nearest whole number of EQUAL bays (never fewer than 1).
        let bays = max(1, Int(rawBays.rounded()))
        let postCount = bays + 1
        let actualSpacing = length / Double(bays)

        var positions: [Double] = []
        for i in 0...bays {
            positions.append((Double(i) * actualSpacing))
        }

        // Did snapping to equal bays meaningfully change the spacing? (i.e. we
        // avoided a short last section).
        let remnant = abs(actualSpacing - desired) > 0.01

        return SpacingResult(
            postCount: postCount,
            actualSpacing: actualSpacing,
            positions: positions,
            sectionCount: bays,
            remnantAvoided: remnant
        )
    }

    /// Resolve the effective desired spacing from a fence type + spacing preference.
    static func desiredSpacing(for type: FenceType, pref: SpacingPref) -> Double {
        type.defaultSpacing * pref.factor
    }
}
