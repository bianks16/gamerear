//
//  Engines.swift
//  GameRear
//
//  Pure business logic — the "why unique" core. All static funcs, no state.
//

import Foundation

// MARK: - StageEngine  (brooder → rearing → release progression)

struct StageAssessment {
    let currentStage: Stage
    let ageDays: Int
    let areaPerBird: Double          // recommended m²/bird at this stage & density
    let nextStage: Stage?
    let daysToNext: Int?
    let nextMoveDate: Date?
    let progress: Double             // 0..1 through the whole rearing timeline
}

enum StageEngine {
    static func assess(_ batch: Batch) -> StageAssessment {
        let preset = SpeciesPresets.preset(for: batch.species)
        let age = batch.ageDays
        let mult = batch.densityLevel.areaMultiplier

        // find the stage window matching the age
        let window = preset.stages.first(where: { age >= $0.startDay && age < $0.endDay })
            ?? preset.stages.last!
        let idx = preset.stages.firstIndex(where: { $0.stage == window.stage }) ?? 0
        let next: Stage? = idx + 1 < preset.stages.count ? preset.stages[idx + 1].stage : nil

        var daysToNext: Int? = nil
        var nextDate: Date? = nil
        if next != nil {
            let d = max(0, window.endDay - age)
            daysToNext = d
            nextDate = Calendar.current.date(byAdding: .day, value: window.endDay,
                                             to: batch.placementDate)
        }

        // overall progress until release age
        let releaseAge = Double(preset.releaseAgeDays + 21)
        let progress = min(1.0, Double(age) / max(1, releaseAge))

        return StageAssessment(
            currentStage: window.stage,
            ageDays: age,
            areaPerBird: window.areaPerBird * mult,
            nextStage: next,
            daysToNext: daysToNext,
            nextMoveDate: nextDate,
            progress: progress
        )
    }

    /// area-per-bird for a given stage & density level (used by onboarding live preview)
    static func areaPerBird(species: Species, stage: Stage, level: DensityLevel) -> Double {
        let preset = SpeciesPresets.preset(for: species)
        let base = preset.stages.first(where: { $0.stage == stage })?.areaPerBird ?? 0.3
        return base * level.areaMultiplier
    }
}

// MARK: - DensityEngine  (stocking density → peck/cannibalism risk)

struct DensityResult {
    let birdsPerM2: Double
    let recommendedPerM2: Double
    let ratio: Double            // actual / recommended  (>1 = crowded)
    let status: RiskStatus
    let peckRiskScore: Int       // 0..100
    let advice: String
}

enum DensityEngine {
    /// recommended density (birds/m²) = 1 / area-per-bird for the stage.
    static func recommendedDensity(species: Species, stage: Stage, level: DensityLevel) -> Double {
        let area = StageEngine.areaPerBird(species: species, stage: stage, level: level)
        return area > 0 ? 1.0 / area : 0
    }

    static func evaluate(birdsPerM2: Double, species: Species, stage: Stage,
                         level: DensityLevel, userPeckPerception: Int = 0) -> DensityResult {
        let rec = recommendedDensity(species: species, stage: stage, level: level)
        let ratio = rec > 0 ? birdsPerM2 / rec : 0

        // base risk from crowding ratio
        var score = 0.0
        if ratio <= 0.8 { score = 8 }
        else if ratio <= 1.0 { score = 22 }
        else if ratio <= 1.25 { score = 50 }
        else if ratio <= 1.6 { score = 75 }
        else { score = 92 }

        // user-observed pecking (1..5) nudges the score up
        score += Double(max(0, userPeckPerception) - 1) * 4
        score = min(100, max(0, score))

        let status: RiskStatus
        if score < 33 { status = .normal }
        else if score < 66 { status = .attention }
        else { status = .danger }

        let advice: String
        switch status {
        case .normal:    advice = "Density is within range. Keep enrichment topped up."
        case .attention: advice = "Slightly crowded — add space, greens and pecking blocks."
        case .danger:    advice = "Overcrowded. Split the group or expand the pen; fit bits/specs to stop cannibalism."
        }

        return DensityResult(birdsPerM2: birdsPerM2, recommendedPerM2: rec, ratio: ratio,
                             status: status, peckRiskScore: Int(score.rounded()), advice: advice)
    }
}

// MARK: - FeedPhaseEngine

struct FeedAssessment {
    let recommendedPhase: String
    let recommendedProtein: Double
    let recommendedDailyG: Double
    let matchesCurrent: Bool
    let changeDue: Bool
    let advice: String
}

enum FeedPhaseEngine {
    static func assess(_ batch: Batch) -> FeedAssessment {
        let preset = SpeciesPresets.preset(for: batch.species)
        let age = batch.ageDays
        let phase = preset.feedPhases.first(where: { age >= $0.startDay && age < $0.endDay })
            ?? preset.feedPhases.last!
        let matches = batch.feed.phase.lowercased().contains(phase.name.split(separator: " ").first.map(String.init)?.lowercased() ?? "")
        let due = !matches
        let advice = due
            ? "At \(age) days the birds should be on \(phase.name) (\(Int(phase.protein))% protein)."
            : "Feed phase matches the birds' age."
        return FeedAssessment(recommendedPhase: phase.name,
                              recommendedProtein: phase.protein,
                              recommendedDailyG: phase.dailyGramsPerBird,
                              matchesCurrent: matches, changeDue: due, advice: advice)
    }

    /// total daily feed for the whole batch, kg
    static func dailyFeedKg(_ batch: Batch) -> Double {
        Double(batch.poultCount) * batch.feed.dailyAmountG / 1000.0
    }
}

// MARK: - PredatorProtectionEngine

struct ProtectionResult {
    let score: Int              // 0..100
    let status: RiskStatus
    let gaps: [String]
    let advice: String
}

enum PredatorProtectionEngine {
    static func evaluate(_ p: ProtectionInfo) -> ProtectionResult {
        var score = 0
        var gaps: [String] = []
        if p.topNetting { score += 40 } else { gaps.append("No top netting — birds of prey / escapes.") }
        if p.electricFence { score += 40 } else { gaps.append("No electric fence — foxes & mustelids.") }
        if p.checksDone >= 1 { score += 20 } else { gaps.append("No perimeter checks logged yet.") }

        let status: RiskStatus
        if score >= 80 { status = .normal }
        else if score >= 40 { status = .attention }
        else { status = .danger }

        let advice: String
        switch status {
        case .normal:    advice = "Pen is well protected. Keep walking the fence line."
        case .attention: advice = "Partial protection — close the gaps below before release."
        case .danger:    advice = "High predation risk. Net the top and energise the fence now."
        }
        return ProtectionResult(score: score, status: status, gaps: gaps, advice: advice)
    }
}

// MARK: - SoftReleaseEngine

struct ReleaseReadiness {
    let ready: Bool
    let score: Int             // 0..100
    let reasons: [String]
    let suggestedDate: Date
    let advice: String
}

enum SoftReleaseEngine {
    static func assess(_ batch: Batch) -> ReleaseReadiness {
        let preset = SpeciesPresets.preset(for: batch.species)
        let age = batch.ageDays
        var score = 0
        var reasons: [String] = []

        if age >= preset.releaseAgeDays { score += 40 }
        else { reasons.append("Birds are \(age)d — release from \(preset.releaseAgeDays)d.") }

        let prot = PredatorProtectionEngine.evaluate(batch.protection)
        if prot.score >= 80 { score += 35 }
        else { reasons.append("Release pen protection is only \(prot.score)%.") }

        if batch.release.returnToFeed { score += 15 } else { reasons.append("Set up return-to-feed hoppers.") }
        if batch.habitat.saved { score += 10 } else { reasons.append("Provide cover, feed rides & water first.") }

        let ready = score >= 75
        let suggested = Calendar.current.date(byAdding: .day,
                                              value: max(0, preset.releaseAgeDays - age),
                                              to: Date()) ?? Date()
        let advice = ready
            ? "Ready for soft release. Open pop-holes gradually and keep feeding inside."
            : "Not ready yet — resolve the points above, then soft-release."
        return ReleaseReadiness(ready: ready, score: min(100, score), reasons: reasons,
                                suggestedDate: suggested, advice: advice)
    }
}

// MARK: - AntiPeckEngine

struct AntiPeckResult {
    let mitigation: Int        // 0..100 how well pecking is controlled
    let status: RiskStatus
    let advice: String
}

enum AntiPeckEngine {
    static func evaluate(_ a: AntiPeckInfo, densityRisk: Int) -> AntiPeckResult {
        var mit = 0
        if a.bitsSpecs { mit += 45 }
        if a.peckBlocks { mit += 25 }
        if a.greens { mit += 20 }
        mit += 10 // baseline husbandry
        mit = min(100, mit)

        // net = how mitigation covers the density-driven risk
        let net = mit - densityRisk
        let status: RiskStatus
        if net >= 10 { status = .normal }
        else if net >= -20 { status = .attention }
        else { status = .danger }

        let advice: String
        switch status {
        case .normal:    advice = "Pecking well controlled for the current density."
        case .attention: advice = "Add greens & pecking blocks; consider bits if it worsens."
        case .danger:    advice = "Fit bits/specs immediately and reduce density — cannibalism likely."
        }
        return AntiPeckResult(mitigation: mit, status: status, advice: advice)
    }
}

// MARK: - CostSurvivalEngine

struct EconomyResult {
    let totalCost: Double
    let survivors: Int
    let costPerSurvivor: Double
    let releasedPct: Double
    let advice: String
}

enum CostSurvivalEngine {
    static func compute(_ batch: Batch) -> EconomyResult {
        let total = batch.cost.costPerBird * Double(batch.poultCount)
        let survivors = Int((Double(batch.poultCount) * batch.cost.survivalPct / 100).rounded())
        let perSurvivor = survivors > 0 ? total / Double(survivors) : 0
        let releasedPct = batch.poultCount > 0
            ? Double(batch.cost.released) / Double(batch.poultCount) * 100 : 0
        let advice: String
        if batch.cost.survivalPct >= 90 { advice = "Strong survival — costs well spent." }
        else if batch.cost.survivalPct >= 75 { advice = "Acceptable survival; review losses by stage." }
        else { advice = "Low survival — check density, predators and health records." }
        return EconomyResult(totalCost: total, survivors: survivors,
                             costPerSurvivor: perSurvivor, releasedPct: releasedPct, advice: advice)
    }
}

// MARK: - MaterialEngine

enum MaterialEngine {
    static func buildList(_ batch: Batch) -> [MaterialItem] {
        let n = Double(batch.poultCount)
        let rearArea = max(batch.rearing.penArea, n * StageEngine.areaPerBird(
            species: batch.species, stage: .rearing, level: batch.densityLevel))
        let feeders = max(2, Int((n / 50).rounded(.up)))
        let drinkers = max(2, Int((n / 60).rounded(.up)))
        let nettingM2 = Int((rearArea * 1.1).rounded())

        return [
            MaterialItem(name: "Brooder house / heat lamps", category: "Pens & Netting", qty: "\(max(1, Int((n/300).rounded(.up)))) unit(s)"),
            MaterialItem(name: "Rearing pen panels", category: "Pens & Netting", qty: "\(Int((rearArea/4).rounded(.up))) panel(s)"),
            MaterialItem(name: "Top anti-predator netting", category: "Pens & Netting", qty: "\(nettingM2) m²"),
            MaterialItem(name: "Electric fence + energiser", category: "Fence & Feeders", qty: "\(Int((rearArea.squareRoot()*4).rounded())) m"),
            MaterialItem(name: "Feed hoppers", category: "Fence & Feeders", qty: "\(feeders)"),
            MaterialItem(name: "Drinkers", category: "Fence & Feeders", qty: "\(drinkers)"),
            MaterialItem(name: "Bits / spectacles", category: "Bits", qty: "\(batch.poultCount) set(s)"),
            MaterialItem(name: "Pecking blocks", category: "Bits", qty: "\(max(2, Int((n/100).rounded(.up))))"),
            MaterialItem(name: "Cover crop seed (rides)", category: "Habitat", qty: "\(Int((rearArea/50).rounded(.up))) kg"),
            MaterialItem(name: "Release pen wire", category: "Habitat", qty: "\(Int((n*0.3).rounded())) m")
        ]
    }
}
