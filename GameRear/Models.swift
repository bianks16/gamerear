//
//  Models.swift
//  GameRear
//
//  All Codable data structures for the game-bird rearing domain.
//

import Foundation
import SwiftUI

// MARK: - Enums

enum Species: String, Codable, CaseIterable, Identifiable {
    case pheasant = "Pheasant"
    case partridge = "Partridge"
    case mixed = "Mixed"
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .pheasant: return "bird.fill"
        case .partridge: return "hare.fill"
        case .mixed: return "leaf.fill"
        }
    }
}

enum UseFrequency: String, Codable, CaseIterable, Identifiable {
    case seasonal = "Seasonal"
    case regular = "Regular"
    case occasional = "Occasional"
    var id: String { rawValue }
}

enum StartMode: String, Codable, CaseIterable, Identifiable {
    case guided = "Guided"
    case quick = "Quick"
    var id: String { rawValue }
}

enum Stage: String, Codable, CaseIterable, Identifiable {
    case brooder = "Brooder"
    case rearing = "Rearing Pen"
    case releasePen = "Release Pen"
    case released = "Released"
    var id: String { rawValue }
    var order: Int {
        switch self {
        case .brooder: return 0
        case .rearing: return 1
        case .releasePen: return 2
        case .released: return 3
        }
    }
    var icon: String {
        switch self {
        case .brooder: return "flame.fill"
        case .rearing: return "square.grid.2x2.fill"
        case .releasePen: return "tree.fill"
        case .released: return "wind"
        }
    }
}

enum DensityLevel: String, Codable, CaseIterable, Identifiable {
    case tight = "Tight"
    case standard = "Standard"
    case low = "Low"
    var id: String { rawValue }
    /// multiplier applied to the base recommended area-per-bird
    var areaMultiplier: Double {
        switch self {
        case .tight: return 0.75
        case .standard: return 1.0
        case .low: return 1.35
        }
    }
}

enum BatchSize: String, Codable, CaseIterable, Identifiable {
    case small = "Small"
    case medium = "Medium"
    case large = "Large"
    var id: String { rawValue }
    var defaultCount: Int {
        switch self {
        case .small: return 50
        case .medium: return 200
        case .large: return 500
        }
    }
}

enum Priority: String, Codable, CaseIterable, Identifiable {
    case low = "Low"
    case normal = "Normal"
    case high = "High"
    var id: String { rawValue }
    var color: Color {
        switch self {
        case .low: return GR.normal
        case .normal: return GR.primary
        case .high: return GR.danger
        }
    }
}

enum RiskStatus: String, Codable {
    case normal = "Normal"
    case attention = "Attention"
    case danger = "Danger"
    var color: Color {
        switch self {
        case .normal: return GR.normal
        case .attention: return GR.attention
        case .danger: return GR.danger
        }
    }
    var icon: String {
        switch self {
        case .normal: return "checkmark.seal.fill"
        case .attention: return "exclamationmark.triangle.fill"
        case .danger: return "xmark.octagon.fill"
        }
    }
}

// MARK: - Sub-structs

struct BrooderInfo: Codable, Equatable {
    var tempC: Double = 35
    var density: Double = 40        // birds / m²
    var starterFeed: String = "Game starter crumb 28%"
    var days: Int = 21
    var saved: Bool = false
}

struct RearingInfo: Codable, Equatable {
    var penArea: Double = 40        // m²
    var densityPerM2: Double = 4
    var shelterPerches: String = "Brushwood + low perches"
    var moveDate: Date? = nil
    var saved: Bool = false
}

struct WelfareInfo: Codable, Equatable {
    var stockingDensity: Double = 4  // birds / m²
    var peckRisk: Int = 2            // 1..5 user perception
    var bitsSpecs: Bool = false
    var enrichment: String = "Straw bales, pecking blocks"
    var saved: Bool = false
}

struct ProtectionInfo: Codable, Equatable {
    var topNetting: Bool = true
    var electricFence: Bool = true
    var groundPredators: String = "Fox, mustelid"
    var checksDone: Int = 0          // periodic checks logged
    var lastCheck: Date? = nil
    var saved: Bool = false
}

struct FeedInfo: Codable, Equatable {
    var phase: String = "Starter"
    var protein: Double = 28
    var water: String = "Ad-lib, clean"
    var dailyAmountG: Double = 20    // g / bird / day
    var saved: Bool = false
}

struct ReleaseInfo: Codable, Equatable {
    var releasePen: String = "Wood release pen 0.5 ha"
    var softRelease: Bool = false
    var returnToFeed: Bool = true
    var date: Date? = nil
    var saved: Bool = false
}

struct HabitatInfo: Codable, Equatable {
    var coverCrops: String = "Maize, kale strips"
    var feedRides: String = "Hoppers along rides"
    var waterPoints: String = "Drinkers at cover edge"
    var notes: String = ""
    var saved: Bool = false
}

struct HealthRecord: Codable, Identifiable, Equatable {
    var id = UUID()
    var date = Date()
    var condition: String = ""
    var parasiteDisease: String = ""
    var treatment: String = ""
    var action: String = ""
}

struct AntiPeckInfo: Codable, Equatable {
    var bitsSpecs: Bool = false
    var peckBlocks: Bool = true
    var greens: Bool = true
    var result: String = ""
    var saved: Bool = false
}

struct CostSurvival: Codable, Equatable {
    var costPerBird: Double = 0
    var survivalPct: Double = 90
    var released: Int = 0
    var currency: String = "£"
    var saved: Bool = false
}

struct PenMarkup: Codable, Identifiable, Equatable {
    var id = UUID()
    var photo: Data? = nil
    var xRel: Double = 0.5          // 0..1 within image
    var yRel: Double = 0.5
    var severity: Int = 2          // 1..5
    var caption: String = ""
    var kind: String = "Netting"   // Netting / Shelter / Feeder / Weak spot
}

struct MaterialItem: Codable, Identifiable, Equatable {
    var id = UUID()
    var name: String
    var category: String
    var qty: String
    var checked: Bool = false
}

struct LayoutItem: Codable, Identifiable, Equatable {
    var id = UUID()
    var label: String
    var symbol: String
    var xRel: Double
    var yRel: Double
    var colorHex: String
}

struct SignoffRecord: Codable, Equatable {
    var reviewer: String = ""
    var result: String = "Pass"
    var comment: String = ""
    var signature: Data? = nil
    var date: Date? = nil
    var saved: Bool = false
}

// MARK: - Batch

struct Batch: Codable, Identifiable, Equatable {
    var id = UUID()
    var title: String = "New Batch"
    var species: Species = .pheasant
    var poultCount: Int = 200
    var placementDate: Date = Date()
    var source: String = ""
    var units: String = "metric"
    var notes: String = ""
    var stage: Stage = .brooder
    var priority: Priority = .normal
    var densityLevel: DensityLevel = .standard
    var photos: [Data] = []
    var createdAt: Date = Date()

    var brooder = BrooderInfo()
    var rearing = RearingInfo()
    var welfare = WelfareInfo()
    var protection = ProtectionInfo()
    var feed = FeedInfo()
    var release = ReleaseInfo()
    var habitat = HabitatInfo()
    var health: [HealthRecord] = []
    var antiPeck = AntiPeckInfo()
    var cost = CostSurvival()
    var markups: [PenMarkup] = []
    var materials: [MaterialItem] = []
    var layout: [LayoutItem] = []
    var signoff = SignoffRecord()

    /// convenience: locked = user pressed "Lock Batch"
    var locked: Bool = false

    var ageDays: Int {
        max(0, Calendar.current.dateComponents([.day], from: placementDate, to: Date()).day ?? 0)
    }
}

// MARK: - Reminder

enum ReminderType: String, Codable, CaseIterable, Identifiable {
    case moveToPen = "Move to Rearing Pen"
    case moveToRelease = "Move to Release Pen"
    case changeFeed = "Change Feed Phase"
    case checkNetting = "Check Netting"
    case checkFence = "Check Electric Fence"
    case softRelease = "Start Soft Release"
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .moveToPen: return "arrow.right.square.fill"
        case .moveToRelease: return "tree.fill"
        case .changeFeed: return "leaf.fill"
        case .checkNetting: return "grid"
        case .checkFence: return "bolt.fill"
        case .softRelease: return "wind"
        }
    }
}

enum RepeatRule: String, Codable, CaseIterable, Identifiable {
    case none = "Once"
    case daily = "Daily"
    case weekly = "Weekly"
    var id: String { rawValue }
}

struct Reminder: Codable, Identifiable, Equatable {
    var id = UUID()
    var type: ReminderType = .moveToPen
    var fireDate: Date = Date().addingTimeInterval(3600)
    var batchId: UUID? = nil
    var batchTitle: String = ""
    var repeatRule: RepeatRule = .none
    var enabled: Bool = true
}

// MARK: - History event

enum HistoryKind: String, Codable {
    case batchAdded, batchUpdated, stageChanged, protectionSaved
    case feedSaved, releaseSaved, healthLogged, reminderSet, signedOff, reportGenerated
    var icon: String {
        switch self {
        case .batchAdded: return "plus.circle.fill"
        case .batchUpdated: return "pencil.circle.fill"
        case .stageChanged: return "arrow.triangle.branch"
        case .protectionSaved: return "shield.fill"
        case .feedSaved: return "leaf.fill"
        case .releaseSaved: return "tree.fill"
        case .healthLogged: return "cross.case.fill"
        case .reminderSet: return "bell.fill"
        case .signedOff: return "signature"
        case .reportGenerated: return "doc.text.fill"
        }
    }
}

struct HistoryEvent: Codable, Identifiable, Equatable {
    var id = UUID()
    var kind: HistoryKind
    var text: String
    var date: Date = Date()
}
