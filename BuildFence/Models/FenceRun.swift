import Foundation

// MARK: - The central entity: a single fence "run" (a boundary line + everything on it)

struct FenceRun: Identifiable, Codable, Equatable {
    var id: UUID = UUID()

    // 00/04 — Identity & onboarding context
    var title: String = "New Run"
    var fenceType: FenceType = .privacyPanel
    var useFrequency: UseFrequency = .occasional
    var priority: Priority = .normal
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var status: RunStatus = .planned
    var photo: Data? = nil

    // 01 — Run dimension capture
    var runLength: Double = 20.0        // meters
    var terrain: Terrain = .level
    var toleranceMM: Double = 10        // mm

    // 02 — Photo markup
    var markups: [Markup] = []

    // 03 — Post spacing
    var spacingPref: SpacingPref = .standard
    var desiredSpacing: Double = 2.4
    var postCount: Int = 0
    var actualSpacing: Double = 0
    var endAdjust: Bool = true          // shift first row to avoid a runt section

    // 04 — Panel / picket count
    var sectionType: SectionType = .panel
    var picketWidth: Double = 0.09      // meters
    var picketGap: Double = 0.05        // meters
    var panelsOrPickets: Int = 0

    // 05 — Corner / end / gate posts
    var cornerPosts: Int = 0
    var endPosts: Int = 2
    var bracing: Bool = true

    // 06 — Slope handling
    var slope: SlopeConfig = SlopeConfig()

    // 07 — Post hole & concrete
    var soil: SoilType = .loam
    var postHole: PostHoleSpec = PostHoleSpec()

    // 08 — Gates
    var gates: [Gate] = []

    // 09 — Height & privacy
    var heightPrivacy: HeightPrivacy = HeightPrivacy()

    // 10 — Rail & fixings
    var railFixings: RailFixings = RailFixings()

    // 11 — Boundary & setback
    var boundary: Boundary = Boundary()

    // 12 — Material list (rebuilt on demand)
    var materials: [MaterialItem] = []
    var reservePercent: Double = 10

    // 13 — Cost estimate
    var costLines: [CostLine] = []
    var laborCost: Double = 0
    var currency: String = "$"

    // 15 — Defects
    var defects: [DefectNote] = []

    // 17 — Build sequence
    var buildSteps: [BuildStep] = []
    var cureDays: Int = 2

    // 18 — Signoff
    var signoff: Signoff = Signoff()

    // 14 — Layout board notes
    var layoutNotes: String = ""

    // MARK: Derived

    /// Number of sections between posts (one fewer than the post count).
    var sectionCount: Int { max(0, postCount - 1) }

    /// Gate posts are counted from the gates list (each gate consumes 2 reinforced posts).
    var gatePosts: Int { gates.count * 2 }

    var totalSpecialPosts: Int { cornerPosts + endPosts + gatePosts }

    var hasGate: Bool { !gates.isEmpty }
}
