import Foundation

// MARK: - Post hole sizing + concrete volume per hole

struct ConcreteResult {
    var depth: Double             // meters
    var diameter: Double          // meters
    var volumePerHole: Double     // m³
    var totalVolume: Double       // m³ across all posts
    var bagsPerHole: Int          // 20kg bags (≈0.011 m³ yield)
    var totalBags: Int
    var note: String
}

enum ConcreteEngine {

    private static let bagYield = 0.011    // m³ per 20kg bag of mixed concrete

    /// Size a post hole by fence height + soil, then compute concrete needed.
    static func compute(fenceHeight: Double,
                        soil: SoilType,
                        postCount: Int,
                        overrideDepth: Double? = nil,
                        overrideDiameter: Double? = nil) -> ConcreteResult {

        let height = max(0.3, fenceHeight)

        // Rule of thumb: bury ~1/3 of the above-ground height, plus a base,
        // adjusted by soil (softer soils need deeper footings).
        let baseDepth = (height / 3.0 + 0.10) * soil.depthFactor
        let depth = max(0.45, overrideDepth ?? baseDepth)

        // Hole ~3× the post width; taller fences use a wider footing.
        let baseDia = 0.20 + (height - 1.2) * 0.04
        let diameter = max(0.20, overrideDiameter ?? baseDia)

        // Cylinder volume minus the post's own footprint (~0.01 m² post).
        let radius = diameter / 2.0
        let holeVol = Double.pi * radius * radius * depth
        let postVol = 0.01 * depth
        let perHole = max(0, holeVol - postVol)

        let posts = max(0, postCount)
        let total = perHole * Double(posts)

        let bagsHole = Int((perHole / bagYield).rounded(.up))
        let bagsTotal = Int((total / bagYield).rounded(.up))

        let note = String(format: "Set %.2f m deep in %@ soil — keeps the fence from heaving or blowing over.",
                          depth, soil.rawValue.lowercased())

        return ConcreteResult(depth: depth,
                              diameter: diameter,
                              volumePerHole: perHole,
                              totalVolume: total,
                              bagsPerHole: bagsHole,
                              totalBags: bagsTotal,
                              note: note)
    }
}
