import Foundation
import CoreGraphics

// MARK: - Sub-models attached to a FenceRun

struct Gate: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String = "Gate"
    var width: Double = 1.0          // meters
    var leaf: GateLeaf = .single
    var swing: SwingDirection = .inward
    var hardwareNote: String = "Standard hinges + latch"
    /// Position along the run (0…1) for the layout board.
    var position: Double = 0.5
}

struct DefectNote: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var type: DefectType = .leaningPost
    var severityRaw: Int = 3
    var fixAction: String = ""
    var caption: String = ""
    var photo: Data? = nil
    var date: Date = Date()

    var severity: Severity { Severity(rawValue: severityRaw) ?? .three }
}

struct Markup: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var label: String = "Obstacle"
    var severityRaw: Int = 2
    var caption: String = ""
    // Normalized position on the photo/canvas (0…1)
    var x: Double = 0.5
    var y: Double = 0.5
    var severity: Severity { Severity(rawValue: severityRaw) ?? .two }
}

struct BuildStep: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var index: Int
    var title: String
    var detail: String
    var isDone: Bool = false
    var isLocked: Bool = false        // gate-locked until concrete cures
}

struct MaterialItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var quantity: Double
    var unit: String
    var note: String = ""
}

struct CostLine: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var label: String
    var amount: Double
}

struct Signoff: Codable, Equatable {
    var reviewer: String = ""
    var decision: SignoffDecision = .pending
    var comment: String = ""
    var signaturePoints: [[CGPoint]] = []   // strokes of finger-drawn signature
    var date: Date = Date()
    var signed: Bool = false
}

struct PostHoleSpec: Codable, Equatable {
    var depth: Double = 0.6           // meters
    var diameter: Double = 0.25       // meters
    var concretePerHole: Double = 0.0 // m³
}

struct SlopeConfig: Codable, Equatable {
    var slopePercent: Double = 0
    var method: SlopeMethod = .stepped
    var stepHeight: Double = 0.15     // meters per step (stepped method)
    var sectionAdjust: Double = 0     // extra length added per section on slope
}

struct Boundary: Codable, Equatable {
    var lineNote: String = ""
    var setback: Double = 0.0         // meters from boundary
    var side: BoundarySide = .north
}

struct HeightPrivacy: Codable, Equatable {
    var height: Double = 1.8          // meters
    var bottomGap: Double = 0.05      // meters
    var boundaryRule: String = ""
    var privacyLevel: Double = 0.7    // 0…1
}

struct RailFixings: Codable, Equatable {
    var railsPerSection: Int = 2
    var brackets: Int = 0
    var screws: Int = 0
    var postCaps: Int = 0
}
