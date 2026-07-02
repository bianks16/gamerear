//
//  SpeciesPresets.swift
//  GameRear
//
//  Per-species tables that drive the stage/density/feed engines.
//  Selecting a species in onboarding changes these live.
//

import Foundation

struct StageWindow {
    let stage: Stage
    let startDay: Int          // age (days) the stage begins
    let endDay: Int            // age (days) the stage ends
    let areaPerBird: Double    // base m² / bird at STANDARD density
}

struct FeedPhasePreset {
    let name: String
    let startDay: Int
    let endDay: Int
    let protein: Double        // %
    let dailyGramsPerBird: Double
}

struct SpeciesPreset {
    let species: Species
    let stages: [StageWindow]
    let feedPhases: [FeedPhasePreset]
    let broodTempStartC: Double
    let broodTempEndC: Double
    let releaseAgeDays: Int
}

enum SpeciesPresets {

    static func preset(for species: Species) -> SpeciesPreset {
        switch species {
        case .pheasant:  return pheasant
        case .partridge: return partridge
        case .mixed:     return mixed
        }
    }

    // Pheasant — classic 6-7 week rearing then release pen
    static let pheasant = SpeciesPreset(
        species: .pheasant,
        stages: [
            StageWindow(stage: .brooder,    startDay: 0,  endDay: 21, areaPerBird: 0.025),
            StageWindow(stage: .rearing,    startDay: 21, endDay: 49, areaPerBird: 0.30),
            StageWindow(stage: .releasePen, startDay: 49, endDay: 70, areaPerBird: 1.2),
            StageWindow(stage: .released,   startDay: 70, endDay: 999, areaPerBird: 5.0)
        ],
        feedPhases: [
            FeedPhasePreset(name: "Starter crumb",  startDay: 0,  endDay: 21, protein: 28, dailyGramsPerBird: 18),
            FeedPhasePreset(name: "Rearer crumb",   startDay: 21, endDay: 42, protein: 22, dailyGramsPerBird: 40),
            FeedPhasePreset(name: "Grower pellet",  startDay: 42, endDay: 70, protein: 20, dailyGramsPerBird: 60),
            FeedPhasePreset(name: "Maintenance",    startDay: 70, endDay: 999, protein: 16, dailyGramsPerBird: 55)
        ],
        broodTempStartC: 35, broodTempEndC: 21, releaseAgeDays: 49
    )

    // Partridge — smaller, tighter timeline, higher protein
    static let partridge = SpeciesPreset(
        species: .partridge,
        stages: [
            StageWindow(stage: .brooder,    startDay: 0,  endDay: 18, areaPerBird: 0.020),
            StageWindow(stage: .rearing,    startDay: 18, endDay: 42, areaPerBird: 0.25),
            StageWindow(stage: .releasePen, startDay: 42, endDay: 63, areaPerBird: 1.0),
            StageWindow(stage: .released,   startDay: 63, endDay: 999, areaPerBird: 4.0)
        ],
        feedPhases: [
            FeedPhasePreset(name: "Starter crumb",  startDay: 0,  endDay: 18, protein: 29, dailyGramsPerBird: 15),
            FeedPhasePreset(name: "Rearer crumb",   startDay: 18, endDay: 38, protein: 24, dailyGramsPerBird: 32),
            FeedPhasePreset(name: "Grower pellet",  startDay: 38, endDay: 63, protein: 20, dailyGramsPerBird: 48),
            FeedPhasePreset(name: "Maintenance",    startDay: 63, endDay: 999, protein: 16, dailyGramsPerBird: 45)
        ],
        broodTempStartC: 35, broodTempEndC: 22, releaseAgeDays: 42
    )

    // Mixed — averaged, conservative
    static let mixed = SpeciesPreset(
        species: .mixed,
        stages: [
            StageWindow(stage: .brooder,    startDay: 0,  endDay: 20, areaPerBird: 0.023),
            StageWindow(stage: .rearing,    startDay: 20, endDay: 46, areaPerBird: 0.28),
            StageWindow(stage: .releasePen, startDay: 46, endDay: 67, areaPerBird: 1.1),
            StageWindow(stage: .released,   startDay: 67, endDay: 999, areaPerBird: 4.5)
        ],
        feedPhases: [
            FeedPhasePreset(name: "Starter crumb",  startDay: 0,  endDay: 20, protein: 28, dailyGramsPerBird: 16),
            FeedPhasePreset(name: "Rearer crumb",   startDay: 20, endDay: 40, protein: 23, dailyGramsPerBird: 36),
            FeedPhasePreset(name: "Grower pellet",  startDay: 40, endDay: 67, protein: 20, dailyGramsPerBird: 54),
            FeedPhasePreset(name: "Maintenance",    startDay: 67, endDay: 999, protein: 16, dailyGramsPerBird: 50)
        ],
        broodTempStartC: 35, broodTempEndC: 21, releaseAgeDays: 46
    )
}
