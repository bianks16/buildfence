import UIKit

// MARK: - Build a fence report PDF with UIGraphicsPDFRenderer

enum PDFExporter {

    static func makeReport(for run: FenceRun,
                           includeSections: Bool,
                           currency: String,
                           units: Units,
                           notes: String) -> URL? {

        let pageW: CGFloat = 612, pageH: CGFloat = 792   // US Letter @72dpi
        let margin: CGFloat = 40
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: pageW, height: pageH))

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("BuildFence-\(run.title.replacingOccurrences(of: " ", with: "_")).pdf")

        let cost = CostEngine.compute(for: run)
        let materials = MaterialEngine.build(for: run)

        do {
            try renderer.writePDF(to: url) { ctx in
                ctx.beginPage()
                var y: CGFloat = margin

                let navy = UIColor(rgb: 0x0E1B2C)
                let orange = UIColor(rgb: 0xF87A1B)
                let gray = UIColor(rgb: 0x44587A)

                func draw(_ text: String, font: UIFont, color: UIColor, x: CGFloat = margin) {
                    let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
                    (text as NSString).draw(at: CGPoint(x: x, y: y), withAttributes: attrs)
                }
                func row(_ left: String, _ right: String, color: UIColor = gray) {
                    let f = UIFont.systemFont(ofSize: 11)
                    (left as NSString).draw(at: CGPoint(x: margin, y: y), withAttributes: [.font: f, .foregroundColor: color])
                    let rf = UIFont.boldSystemFont(ofSize: 11)
                    let size = (right as NSString).size(withAttributes: [.font: rf])
                    (right as NSString).draw(at: CGPoint(x: pageW - margin - size.width, y: y),
                                             withAttributes: [.font: rf, .foregroundColor: navy])
                    y += 18
                }
                func rule() {
                    let p = UIBezierPath()
                    p.move(to: CGPoint(x: margin, y: y))
                    p.addLine(to: CGPoint(x: pageW - margin, y: y))
                    UIColor(rgb: 0xC6D8ED).setStroke()
                    p.lineWidth = 1; p.stroke()
                    y += 14
                }
                func pageBreakIfNeeded() {
                    if y > pageH - 80 { ctx.beginPage(); y = margin }
                }

                // Header band
                navy.setFill()
                UIBezierPath(rect: CGRect(x: 0, y: 0, width: pageW, height: 70)).fill()
                ("BUILD FENCE" as NSString).draw(at: CGPoint(x: margin, y: 18),
                    withAttributes: [.font: UIFont.boldSystemFont(ofSize: 22), .foregroundColor: orange])
                (run.title as NSString).draw(at: CGPoint(x: margin, y: 46),
                    withAttributes: [.font: UIFont.systemFont(ofSize: 12), .foregroundColor: UIColor.white])
                y = 90

                draw("Fence Report", font: .boldSystemFont(ofSize: 16), color: navy); y += 26
                rule()
                row("Fence type", run.fenceType.rawValue)
                row("Run length", String(format: "%.1f %@", run.runLength, units.lengthUnit))
                row("Terrain", run.terrain.rawValue + (run.slope.slopePercent > 0 ? String(format: " (%.0f%%, %@)", run.slope.slopePercent, run.slope.method.rawValue) : ""))
                row("Posts", "\(run.postCount) (\(run.totalSpecialPosts) reinforced)")
                row("Spacing", String(format: "%.2f %@", run.actualSpacing, units.lengthUnit))
                row("Sections", "\(run.sectionCount) (\(run.panelsOrPickets) \(run.sectionType == .panel ? "panels" : "pickets"))")
                row("Height", String(format: "%.2f %@", run.heightPrivacy.height, units.lengthUnit))
                row("Post holes", String(format: "%.2f m deep × %.2f m ø", run.postHole.depth, run.postHole.diameter))
                row("Gates", run.hasGate ? "\(run.gates.count)" : "None")
                y += 8

                if includeSections {
                    pageBreakIfNeeded()
                    draw("Materials", font: .boldSystemFont(ofSize: 15), color: navy); y += 24
                    rule()
                    for m in materials {
                        pageBreakIfNeeded()
                        let q = m.quantity == m.quantity.rounded() ? String(Int(m.quantity)) : String(format: "%.2f", m.quantity)
                        row(m.name + (m.note.isEmpty ? "" : " — \(m.note)"), "\(q) \(m.unit)")
                    }
                    y += 8

                    pageBreakIfNeeded()
                    draw("Cost Estimate", font: .boldSystemFont(ofSize: 15), color: navy); y += 24
                    rule()
                    for line in cost.lines {
                        pageBreakIfNeeded()
                        row(line.label, currency + String(format: "%.2f", line.amount))
                    }
                    row("Reserve", currency + String(format: "%.2f", cost.reserve))
                    row("TOTAL", currency + String(format: "%.2f", cost.total), color: navy)
                    y += 8
                }

                if !run.defects.isEmpty {
                    pageBreakIfNeeded()
                    draw("Defects", font: .boldSystemFont(ofSize: 15), color: navy); y += 24
                    rule()
                    for d in run.defects {
                        pageBreakIfNeeded()
                        row("\(d.type.rawValue) (sev \(d.severity.label))", d.fixAction.isEmpty ? "—" : d.fixAction)
                    }
                    y += 8
                }

                pageBreakIfNeeded()
                draw("Sign-off: \(run.signoff.decision.rawValue)", font: .boldSystemFont(ofSize: 13), color: navy); y += 22
                if !run.signoff.reviewer.isEmpty { row("Reviewer", run.signoff.reviewer) }
                if !notes.isEmpty {
                    y += 6
                    let para = NSMutableParagraphStyle(); para.lineBreakMode = .byWordWrapping
                    (notes as NSString).draw(in: CGRect(x: margin, y: y, width: pageW - margin*2, height: 120),
                        withAttributes: [.font: UIFont.systemFont(ofSize: 11), .foregroundColor: gray, .paragraphStyle: para])
                }
            }
            return url
        } catch {
            return nil
        }
    }
}
