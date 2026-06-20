import SwiftUI

// MARK: - Signature fence graphics (pure Path/Shape, iOS 14 safe, no Canvas)

/// Blue boundary line with evenly-spaced orange post markers and yellow concrete blobs.
struct FenceLineView: View {
    var postCount: Int
    var showConcrete: Bool = true
    var animatedFraction: CGFloat = 1.0   // 0…1 reveal for splash/onboarding

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let baseY = h * 0.62
            let count = max(2, postCount)
            let inset: CGFloat = 18
            let usable = w - inset * 2
            ZStack {
                // Boundary line
                Path { p in
                    p.move(to: CGPoint(x: inset, y: baseY))
                    p.addLine(to: CGPoint(x: inset + usable * animatedFraction, y: baseY))
                }
                .stroke(Theme.line, style: StrokeStyle(lineWidth: 4, lineCap: .round))

                // Posts + concrete + rails
                ForEach(0..<count, id: \.self) { i in
                    let t = CGFloat(i) / CGFloat(count - 1)
                    let x = inset + usable * t
                    let visible = t <= animatedFraction + 0.001
                    Group {
                        if visible {
                            if showConcrete {
                                Ellipse()
                                    .fill(Theme.concrete)
                                    .frame(width: 16, height: 9)
                                    .position(x: x, y: baseY + 3)
                            }
                            RoundedRectangle(cornerRadius: 2.5)
                                .fill(Theme.post)
                                .frame(width: 7, height: h * 0.42)
                                .position(x: x, y: baseY - h * 0.21)
                        }
                    }
                }

                // Rail between first and last visible posts
                let lastX = inset + usable * animatedFraction
                Path { p in
                    p.move(to: CGPoint(x: inset, y: baseY - h * 0.26))
                    p.addLine(to: CGPoint(x: lastX, y: baseY - h * 0.26))
                    p.move(to: CGPoint(x: inset, y: baseY - h * 0.12))
                    p.addLine(to: CGPoint(x: lastX, y: baseY - h * 0.12))
                }
                .stroke(Theme.cardAlt.opacity(0.9), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            }
        }
    }
}

/// Fence on a slope rendered either stepped (boxes in steps) or raked (parallelograms).
struct SlopeDiagram: View {
    var method: SlopeMethod
    var slopePercent: Double
    var sections: Int = 5

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let n = max(2, min(8, sections))
            let segW = (w - 24) / CGFloat(n)
            let rise = CGFloat(min(0.6, max(0.0, slopePercent / 100.0))) * h
            let baseBottom = h - 14
            ZStack {
                // Ground slope line
                Path { p in
                    p.move(to: CGPoint(x: 12, y: baseBottom))
                    p.addLine(to: CGPoint(x: w - 12, y: baseBottom - rise))
                }
                .stroke(Theme.secondary, style: StrokeStyle(lineWidth: 3, dash: [6, 5]))

                ForEach(0..<n, id: \.self) { i in
                    self.section(index: i, segW: segW, baseBottom: baseBottom, rise: rise, n: n, h: h)
                }
            }
        }
    }

    private func groundY(at x: CGFloat, w: CGFloat, baseBottom: CGFloat, rise: CGFloat) -> CGFloat {
        let t = (x - 12) / max(1, (w - 24))
        return baseBottom - rise * t
    }

    @ViewBuilder
    private func section(index i: Int, segW: CGFloat, baseBottom: CGFloat, rise: CGFloat, n: Int, h: CGFloat) -> some View {
        let x0 = 12 + segW * CGFloat(i)
        let x1 = x0 + segW
        let panelH = h * 0.45
        let gLeft = baseBottom - rise * (CGFloat(i) / CGFloat(n))
        let gRight = baseBottom - rise * (CGFloat(i + 1) / CGFloat(n))
        if method == .stepped {
            // Horizontal-top box stepping with the ground (use the higher ground point as top ref)
            let top = min(gLeft, gRight) - panelH
            Path { p in
                p.move(to: CGPoint(x: x0 + 2, y: top))
                p.addLine(to: CGPoint(x: x1 - 2, y: top))
                p.addLine(to: CGPoint(x: x1 - 2, y: gRight))
                p.addLine(to: CGPoint(x: x0 + 2, y: gLeft))
                p.closeSubpath()
            }
            .fill(Theme.line.opacity(0.30))
            Path { p in
                p.move(to: CGPoint(x: x0 + 2, y: top))
                p.addLine(to: CGPoint(x: x1 - 2, y: top))
            }
            .stroke(Theme.line, lineWidth: 2.5)
        } else {
            // Raked: top follows slope
            Path { p in
                p.move(to: CGPoint(x: x0 + 2, y: gLeft - panelH))
                p.addLine(to: CGPoint(x: x1 - 2, y: gRight - panelH))
                p.addLine(to: CGPoint(x: x1 - 2, y: gRight))
                p.addLine(to: CGPoint(x: x0 + 2, y: gLeft))
                p.closeSubpath()
            }
            .fill(Theme.line.opacity(0.30))
            Path { p in
                p.move(to: CGPoint(x: x0 + 2, y: gLeft - panelH))
                p.addLine(to: CGPoint(x: x1 - 2, y: gRight - panelH))
            }
            .stroke(Theme.line, lineWidth: 2.5)
        }
        // Posts at the segment ends
        Rectangle().fill(Theme.post)
            .frame(width: 5, height: panelH + 6)
            .position(x: x0 + 2, y: gLeft - panelH / 2)
    }
}

/// Cross-section of a post hole with depth scale and concrete fill.
struct PostHoleDiagram: View {
    var depth: Double
    var diameter: Double
    var postHeight: Double

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let groundY = h * 0.38
            let holeW = max(28, CGFloat(diameter / 0.5) * (w * 0.28))
            let holeDepthPx = CGFloat(min(1.0, depth / 1.2)) * (h - groundY - 14)
            let cx = w * 0.5
            ZStack {
                // Soil
                Rectangle().fill(Theme.bgSoft)
                    .frame(width: w, height: h - groundY)
                    .position(x: w/2, y: groundY + (h - groundY)/2)
                // Ground line
                Path { p in
                    p.move(to: CGPoint(x: 8, y: groundY))
                    p.addLine(to: CGPoint(x: w - 8, y: groundY))
                }.stroke(Theme.textMuted, lineWidth: 2)

                // Concrete in hole (yellow)
                Path { p in
                    p.addRoundedRect(in: CGRect(x: cx - holeW/2, y: groundY, width: holeW, height: holeDepthPx),
                                     cornerSize: CGSize(width: 6, height: 6))
                }
                .fill(Theme.concrete.opacity(0.85))

                // Post (orange) — extends above ground
                RoundedRectangle(cornerRadius: 3)
                    .fill(Theme.post)
                    .frame(width: max(8, holeW * 0.34), height: groundY + holeDepthPx - 10)
                    .position(x: cx, y: (groundY - (groundY - 14)/2) + holeDepthPx/2 - 2)

                // Depth label arrow
                Path { p in
                    p.move(to: CGPoint(x: cx + holeW/2 + 14, y: groundY))
                    p.addLine(to: CGPoint(x: cx + holeW/2 + 14, y: groundY + holeDepthPx))
                }.stroke(Theme.line, lineWidth: 1.5)
            }
        }
    }
}

/// Gate opening with single/double leaf and a swing arc.
struct GateDiagram: View {
    var leaf: GateLeaf
    var swing: SwingDirection

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let postW: CGFloat = 10
            let topY = h * 0.2
            let botY = h * 0.85
            ZStack {
                // Gate posts (reinforced)
                RoundedRectangle(cornerRadius: 3).fill(Theme.gate)
                    .frame(width: postW, height: botY - topY)
                    .position(x: postW, y: (topY + botY)/2)
                RoundedRectangle(cornerRadius: 3).fill(Theme.gate)
                    .frame(width: postW, height: botY - topY)
                    .position(x: w - postW, y: (topY + botY)/2)

                if leaf == .single {
                    self.leafView(x0: postW, x1: w - postW, topY: topY, botY: botY)
                } else {
                    self.leafView(x0: postW, x1: w/2, topY: topY, botY: botY)
                    self.leafView(x0: w/2, x1: w - postW, topY: topY, botY: botY)
                }
            }
        }
    }

    @ViewBuilder
    private func leafView(x0: CGFloat, x1: CGFloat, topY: CGFloat, botY: CGFloat) -> some View {
        Path { p in
            p.addRect(CGRect(x: x0 + 4, y: topY + 4, width: (x1 - x0) - 8, height: (botY - topY) - 8))
        }
        .stroke(Theme.line, lineWidth: 2.5)
        // Swing arc
        if swing != .sliding {
            Path { p in
                p.move(to: CGPoint(x: x0 + 4, y: botY - 4))
                p.addQuadCurve(to: CGPoint(x: x1 - 4, y: botY - 4),
                               control: CGPoint(x: (x0 + x1)/2, y: topY - 6))
            }
            .stroke(Theme.primary.opacity(0.55), style: StrokeStyle(lineWidth: 1.6, dash: [4, 4]))
        }
    }
}

/// Top-down layout plan: the run line, posts, corners and gate markers.
struct LayoutBoardCanvas: View {
    var run: FenceRun

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let pad: CGFloat = 26
            let isL = run.cornerPosts > 0
            ZStack {
                RoundedRectangle(cornerRadius: 14).fill(Theme.bgDepth)

                // Run line (L-shaped if there are corners, else straight)
                Path { p in
                    if isL {
                        p.move(to: CGPoint(x: pad, y: h - pad))
                        p.addLine(to: CGPoint(x: pad, y: pad))
                        p.addLine(to: CGPoint(x: w - pad, y: pad))
                    } else {
                        p.move(to: CGPoint(x: pad, y: h * 0.5))
                        p.addLine(to: CGPoint(x: w - pad, y: h * 0.5))
                    }
                }
                .stroke(Theme.line, style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))

                // Posts along the line
                ForEach(Array(self.postPoints(w: w, h: h, pad: pad, isL: isL).enumerated()), id: \.offset) { _, pt in
                    Circle().fill(Theme.post).frame(width: 9, height: 9).position(pt)
                }

                // Corner marker
                if isL {
                    Circle().stroke(Theme.secondary, lineWidth: 3).frame(width: 18, height: 18)
                        .position(x: pad, y: pad)
                }

                // Gate markers
                ForEach(run.gates) { gate in
                    let pt = self.gatePoint(gate: gate, w: w, h: h, pad: pad, isL: isL)
                    Image(systemName: "door.left.hand.open")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Theme.gate)
                        .position(pt)
                }
            }
        }
    }

    private func postPoints(w: CGFloat, h: CGFloat, pad: CGFloat, isL: Bool) -> [CGPoint] {
        let count = max(2, run.postCount)
        var pts: [CGPoint] = []
        if isL {
            let half = count / 2
            for i in 0...half {
                let t = CGFloat(i) / CGFloat(max(1, half))
                pts.append(CGPoint(x: pad, y: (h - pad) - (h - pad - pad) * t))
            }
            for i in 0...(count - half) {
                let t = CGFloat(i) / CGFloat(max(1, count - half))
                pts.append(CGPoint(x: pad + (w - pad - pad) * t, y: pad))
            }
        } else {
            for i in 0..<count {
                let t = CGFloat(i) / CGFloat(count - 1)
                pts.append(CGPoint(x: pad + (w - pad - pad) * t, y: h * 0.5))
            }
        }
        return pts
    }

    private func gatePoint(gate: Gate, w: CGFloat, h: CGFloat, pad: CGFloat, isL: Bool) -> CGPoint {
        if isL {
            return CGPoint(x: pad + (w - pad - pad) * CGFloat(gate.position), y: pad)
        } else {
            return CGPoint(x: pad + (w - pad - pad) * CGFloat(gate.position), y: h * 0.5)
        }
    }
}
