import SwiftUI

// MARK: - Core domain enumerations for Build Fence

enum FenceType: String, Codable, CaseIterable, Identifiable {
    case privacyPanel = "Privacy Panel"
    case picket = "Picket"
    case ranchRail = "Ranch Rail"
    case chainLink = "Chain-link"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .privacyPanel: return "rectangle.fill"
        case .picket: return "chart.bar.fill"
        case .ranchRail: return "minus.rectangle.fill"
        case .chainLink: return "grid"
        }
    }

    /// Typical post spacing (meters) used as a sensible default for this fence style.
    var defaultSpacing: Double {
        switch self {
        case .privacyPanel: return 2.4
        case .picket: return 2.4
        case .ranchRail: return 2.6
        case .chainLink: return 3.0
        }
    }

    /// Whether the style is built as solid panels (true) or individual pickets/rails (false).
    var isPanelStyle: Bool {
        switch self {
        case .privacyPanel, .chainLink: return true
        case .picket, .ranchRail: return false
        }
    }
}

enum UseFrequency: String, Codable, CaseIterable, Identifiable {
    case oneOff = "One-off"
    case occasional = "Occasional"
    case regular = "Regular"
    var id: String { rawValue }
}

enum SpacingPref: String, Codable, CaseIterable, Identifiable {
    case tight = "Tight"
    case standard = "Standard"
    case wide = "Wide"
    var id: String { rawValue }

    /// Multiplier applied to the fence type's default spacing.
    var factor: Double {
        switch self {
        case .tight: return 0.8
        case .standard: return 1.0
        case .wide: return 1.2
        }
    }
}

enum Terrain: String, Codable, CaseIterable, Identifiable {
    case level = "Level"
    case slope = "Slope"
    var id: String { rawValue }

    var iconName: String { self == .level ? "equal" : "line.diagonal" }
}

enum BoundarySide: String, Codable, CaseIterable, Identifiable {
    case north = "North"
    case south = "South"
    case east = "East"
    case west = "West"
    var id: String { rawValue }
}

enum SoilType: String, Codable, CaseIterable, Identifiable {
    case sandy = "Sandy"
    case loam = "Loam"
    case clay = "Clay"
    case rocky = "Rocky"
    var id: String { rawValue }

    /// Depth multiplier — softer soils need deeper holes for the same height.
    var depthFactor: Double {
        switch self {
        case .sandy: return 1.25
        case .loam: return 1.0
        case .clay: return 0.95
        case .rocky: return 0.85
        }
    }

    var iconName: String {
        switch self {
        case .sandy: return "circle.grid.3x3.fill"
        case .loam: return "leaf.fill"
        case .clay: return "square.stack.3d.down.right.fill"
        case .rocky: return "mountain.2.fill"
        }
    }
}

enum SlopeMethod: String, Codable, CaseIterable, Identifiable {
    case stepped = "Stepped"
    case raked = "Raked"
    var id: String { rawValue }

    var detail: String {
        switch self {
        case .stepped: return "Horizontal sections in steps"
        case .raked: return "Sections follow the slope angle"
        }
    }
}

enum SectionType: String, Codable, CaseIterable, Identifiable {
    case panel = "Panel"
    case picket = "Picket"
    var id: String { rawValue }
}

enum PostMaterial: String, Codable, CaseIterable, Identifiable {
    case wood = "Wood"
    case steel = "Steel"
    case concrete = "Concrete"
    case aluminum = "Aluminum"
    var id: String { rawValue }
}

enum PanelMaterial: String, Codable, CaseIterable, Identifiable {
    case timber = "Timber"
    case composite = "Composite"
    case vinyl = "Vinyl"
    case metal = "Metal"
    var id: String { rawValue }
}

enum SwingDirection: String, Codable, CaseIterable, Identifiable {
    case inward = "Inward"
    case outward = "Outward"
    case sliding = "Sliding"
    var id: String { rawValue }
}

enum GateLeaf: String, Codable, CaseIterable, Identifiable {
    case single = "Single"
    case double = "Double"
    var id: String { rawValue }
}

enum Units: String, Codable, CaseIterable, Identifiable {
    case metric = "Metric"
    case imperial = "Imperial"
    var id: String { rawValue }

    var lengthUnit: String { self == .metric ? "m" : "ft" }
    var smallUnit: String { self == .metric ? "mm" : "in" }
    var volumeUnit: String { self == .metric ? "m³" : "ft³" }
}

enum ThemeMode: String, Codable, CaseIterable, Identifiable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"
    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

enum RunStatus: String, Codable, CaseIterable, Identifiable {
    case planned = "Planned"
    case inProgress = "In Progress"
    case curing = "Curing"
    case done = "Done"
    var id: String { rawValue }

    var tint: Color {
        switch self {
        case .planned: return Theme.line
        case .inProgress: return Theme.line
        case .curing: return Theme.attention
        case .done: return Theme.ok
        }
    }
}

enum Priority: String, Codable, CaseIterable, Identifiable {
    case low = "Low"
    case normal = "Normal"
    case high = "High"
    var id: String { rawValue }

    var tint: Color {
        switch self {
        case .low: return Theme.line
        case .normal: return Theme.secondary
        case .high: return Theme.defect
        }
    }
}

enum DefectType: String, Codable, CaseIterable, Identifiable {
    case leaningPost = "Leaning Post"
    case rot = "Rot"
    case loosePanel = "Loose Panel"
    case rust = "Rust"
    case crackedConcrete = "Cracked Concrete"
    var id: String { rawValue }
}

enum ReminderType: String, Codable, CaseIterable, Identifiable {
    case concreteCured = "Concrete Cured — Set Panels"
    case buyPosts = "Buy More Posts"
    case checkPlumb = "Check Posts Plumb"
    case inspect = "Inspect Fence"
    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .concreteCured: return "checkmark.seal.fill"
        case .buyPosts: return "cart.fill"
        case .checkPlumb: return "level.fill"
        case .inspect: return "magnifyingglass"
        }
    }
}

enum RepeatInterval: String, Codable, CaseIterable, Identifiable {
    case none = "None"
    case daily = "Daily"
    case weekly = "Weekly"
    var id: String { rawValue }
}

enum SignoffDecision: String, Codable, CaseIterable, Identifiable {
    case approved = "Approved"
    case rejected = "Rejected"
    case pending = "Pending"
    var id: String { rawValue }

    var tint: Color {
        switch self {
        case .approved: return Theme.ok
        case .rejected: return Theme.defect
        case .pending: return Theme.attention
        }
    }
}

enum ReportFormat: String, Codable, CaseIterable, Identifiable {
    case summary = "Summary"
    case detailed = "Detailed"
    var id: String { rawValue }
}

enum Severity: Int, Codable, CaseIterable, Identifiable {
    case one = 1, two, three, four, five
    var id: Int { rawValue }
    var label: String { "\(rawValue)/5" }
    var tint: Color {
        switch rawValue {
        case 1, 2: return Theme.ok
        case 3: return Theme.attention
        default: return Theme.defect
        }
    }
}
