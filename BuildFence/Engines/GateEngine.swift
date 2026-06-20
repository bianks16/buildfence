import Foundation

// MARK: - Gate hardware + reinforced post planning

struct GateHardware {
    var hinges: Int
    var latches: Int
    var dropBolts: Int
    var reinforcedPosts: Int
    var summary: String
}

enum GateEngine {

    /// Work out hinges / latch / drop bolts and the reinforced posts for a gate.
    static func hardware(for gate: Gate) -> GateHardware {
        let wide = gate.width > 1.2
        var hinges: Int
        var latches = 1
        var dropBolts = 0
        let posts = 2  // every gate hangs between two reinforced posts

        switch gate.leaf {
        case .single:
            hinges = wide ? 3 : 2
        case .double:
            hinges = wide ? 6 : 4
            dropBolts = 1          // holds the inactive leaf
        }

        if gate.swing == .sliding {
            hinges = 0
            latches = 1
        }

        let parts = gate.swing == .sliding
            ? "\(latches) latch + roller track + 2 guide posts"
            : "\(hinges) hinges, \(latches) latch" + (dropBolts > 0 ? ", \(dropBolts) drop bolt" : "")

        let summary = "\(gate.leaf.rawValue) \(gate.swing.rawValue.lowercased()): \(parts)"

        return GateHardware(hinges: hinges,
                            latches: latches,
                            dropBolts: dropBolts,
                            reinforcedPosts: posts,
                            summary: summary)
    }

    /// Aggregate hardware across all gates of a run.
    static func totals(for gates: [Gate]) -> GateHardware {
        var h = 0, l = 0, d = 0, p = 0
        for g in gates {
            let hw = hardware(for: g)
            h += hw.hinges; l += hw.latches; d += hw.dropBolts; p += hw.reinforcedPosts
        }
        return GateHardware(hinges: h, latches: l, dropBolts: d, reinforcedPosts: p,
                            summary: "\(gates.count) gate(s): \(h) hinges, \(l) latches, \(d) drop bolts, \(p) posts")
    }
}
