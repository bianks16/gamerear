//
//  PDFExporter.swift
//  GameRear
//
//  Builds a local PDF report for a batch and shares it via UIActivityViewController.
//

import UIKit
import SwiftUI

struct ReportOptions {
    var includeStages = true
    var includeFeed = true
    var includeProtection = true
    var includeRelease = true
    var includeEconomy = true
    var notes = ""
}

enum PDFExporter {

    static func generate(for batch: Batch, options: ReportOptions) -> URL? {
        let pageW: CGFloat = 595, pageH: CGFloat = 842   // A4 @72dpi
        let margin: CGFloat = 40
        let format = UIGraphicsPDFRendererFormat()
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: pageW, height: pageH), format: format)

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("GameRear-\(batch.title.replacingOccurrences(of: " ", with: "_")).pdf")

        do {
            try renderer.writePDF(to: url) { ctx in
                ctx.beginPage()
                var y: CGFloat = margin

                func text(_ s: String, size: CGFloat, weight: UIFont.Weight = .regular, color: UIColor = UIColor(GR.textPrimary)) {
                    let font = UIFont.systemFont(ofSize: size, weight: weight)
                    let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
                    let rect = CGRect(x: margin, y: y, width: pageW - margin * 2, height: size + 8)
                    s.draw(in: rect, withAttributes: attrs)
                    y += size + 8
                }
                func line(_ label: String, _ value: String) {
                    let font = UIFont.systemFont(ofSize: 12)
                    let bold = UIFont.systemFont(ofSize: 12, weight: .semibold)
                    (label + ":  ").draw(at: CGPoint(x: margin, y: y),
                                         withAttributes: [.font: bold, .foregroundColor: UIColor(GR.textSecondary)])
                    let offset = margin + 150
                    value.draw(in: CGRect(x: offset, y: y, width: pageW - offset - margin, height: 40),
                               withAttributes: [.font: font, .foregroundColor: UIColor(GR.textPrimary)])
                    y += 20
                }
                func section(_ title: String) {
                    y += 8
                    UIColor(GR.primary).setFill()
                    UIBezierPath(rect: CGRect(x: margin, y: y + 4, width: pageW - margin * 2, height: 2)).fill()
                    text(title, size: 15, weight: .bold, color: UIColor(GR.primaryActive))
                }
                func pageBreakIfNeeded() {
                    if y > pageH - 90 { ctx.beginPage(); y = margin }
                }

                // Header
                UIColor(GR.primary).setFill()
                UIBezierPath(rect: CGRect(x: 0, y: 0, width: pageW, height: 8)).fill()
                text("Game Rear — Batch Report", size: 22, weight: .bold, color: UIColor(GR.primaryActive))
                text(batch.title, size: 16, weight: .semibold)
                text("Generated \(Fmt.shortDate.string(from: Date()))", size: 11, color: UIColor(GR.textSecondary))

                section("Overview")
                line("Species", batch.species.rawValue)
                line("Poult count", "\(batch.poultCount)")
                line("Placed", Fmt.date(batch.placementDate))
                line("Age", "\(batch.ageDays) days")
                line("Stage", batch.stage.rawValue)
                line("Source", batch.source.isEmpty ? "—" : batch.source)

                if options.includeStages {
                    let d = DensityEngine.evaluate(birdsPerM2: batch.welfare.stockingDensity,
                                                   species: batch.species, stage: batch.stage,
                                                   level: batch.densityLevel,
                                                   userPeckPerception: batch.welfare.peckRisk)
                    section("Stages & Density")
                    line("Density level", batch.densityLevel.rawValue)
                    line("Stocking density", "\(Fmt.num(batch.welfare.stockingDensity,1)) birds/m²")
                    line("Recommended", "\(Fmt.num(d.recommendedPerM2,1)) birds/m²")
                    line("Peck risk", "\(d.peckRiskScore)/100 (\(d.status.rawValue))")
                    pageBreakIfNeeded()
                }
                if options.includeFeed {
                    let f = FeedPhaseEngine.assess(batch)
                    section("Feed")
                    line("Current phase", batch.feed.phase)
                    line("Protein", "\(Fmt.num(batch.feed.protein,0))%")
                    line("Recommended", "\(f.recommendedPhase) (\(Fmt.num(f.recommendedProtein,0))%)")
                    line("Daily feed", "\(Fmt.num(FeedPhaseEngine.dailyFeedKg(batch),1)) kg/day")
                    pageBreakIfNeeded()
                }
                if options.includeProtection {
                    let p = PredatorProtectionEngine.evaluate(batch.protection)
                    section("Predator Protection")
                    line("Top netting", batch.protection.topNetting ? "Yes" : "No")
                    line("Electric fence", batch.protection.electricFence ? "Yes" : "No")
                    line("Checks logged", "\(batch.protection.checksDone)")
                    line("Protection score", "\(p.score)/100 (\(p.status.rawValue))")
                    pageBreakIfNeeded()
                }
                if options.includeRelease {
                    let r = SoftReleaseEngine.assess(batch)
                    section("Release")
                    line("Release pen", batch.release.releasePen)
                    line("Soft release", batch.release.softRelease ? "Yes" : "No")
                    line("Readiness", "\(r.score)/100 (\(r.ready ? "Ready" : "Not yet"))")
                    line("Suggested date", Fmt.date(r.suggestedDate))
                    pageBreakIfNeeded()
                }
                if options.includeEconomy {
                    let e = CostSurvivalEngine.compute(batch)
                    section("Cost & Survival")
                    line("Cost per bird", Fmt.money(batch.cost.costPerBird, batch.cost.currency))
                    line("Total cost", Fmt.money(e.totalCost, batch.cost.currency))
                    line("Survival", "\(Fmt.num(batch.cost.survivalPct,0))% (\(e.survivors) birds)")
                    line("Released", "\(batch.cost.released)")
                    pageBreakIfNeeded()
                }
                if !options.notes.isEmpty {
                    section("Notes")
                    text(options.notes, size: 12, color: UIColor(GR.textPrimary))
                }

                y += 16
                text("Local record — Game Rear. Estimative guidance, not veterinary advice.",
                     size: 9, color: UIColor(GR.textDisabled))
            }
            return url
        } catch {
            return nil
        }
    }
}

// Share sheet wrapper
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
