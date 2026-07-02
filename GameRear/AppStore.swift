//
//  AppStore.swift
//  GameRear
//
//  Single source of truth. Persists to UserDefaults as JSON (no account, all local).
//

import SwiftUI
import Combine

final class AppStore: ObservableObject {
    @Published var batches: [Batch] = []
    @Published var reminders: [Reminder] = []
    @Published var history: [HistoryEvent] = []
    @Published var selectedBatchId: UUID? = nil

    private let key = "gamerear.state.v1"
    private var bag = Set<AnyCancellable>()

    struct Persisted: Codable {
        var batches: [Batch]
        var reminders: [Reminder]
        var history: [HistoryEvent]
    }

    init() {
        load()
        // debug helper: `--args -seedSample` seeds a sample batch when empty (no effect on normal launch)
        if CommandLine.arguments.contains("-seedSample") && batches.isEmpty {
            loadSample()
        }
        // debounced autosave whenever anything changes
        objectWillChange
            .debounce(for: .milliseconds(400), scheduler: RunLoop.main)
            .sink { [weak self] _ in self?.save() }
            .store(in: &bag)
    }

    // MARK: Persistence

    func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode(Persisted.self, from: data) else { return }
        batches = decoded.batches
        reminders = decoded.reminders
        history = decoded.history
    }

    func save() {
        let p = Persisted(batches: batches, reminders: reminders, history: history)
        if let data = try? JSONEncoder().encode(p) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    // MARK: Batch CRUD

    func addBatch(_ batch: Batch) {
        batches.insert(batch, at: 0)
        log(.batchAdded, "Added batch “\(batch.title)” (\(batch.poultCount) \(batch.species.rawValue))")
    }

    func update(_ batch: Batch) {
        guard let idx = batches.firstIndex(where: { $0.id == batch.id }) else { return }
        batches[idx] = batch
    }

    func duplicate(_ batch: Batch) {
        var copy = batch
        copy.id = UUID()
        copy.title = batch.title + " (copy)"
        copy.createdAt = Date()
        batches.insert(copy, at: 0)
        log(.batchAdded, "Duplicated batch “\(batch.title)”")
    }

    func delete(_ batch: Batch) {
        batches.removeAll { $0.id == batch.id }
        reminders.removeAll { $0.batchId == batch.id }
    }

    func binding(for batch: Batch) -> Binding<Batch> {
        Binding<Batch>(
            get: { self.batches.first(where: { $0.id == batch.id }) ?? batch },
            set: { newValue in self.update(newValue) }
        )
    }

    var latestBatch: Batch? { batches.first }

    /// currently active batch (selected, else the newest)
    var activeBatch: Batch? {
        batches.first(where: { $0.id == selectedBatchId }) ?? batches.first
    }

    func activeBinding() -> Binding<Batch>? {
        guard let b = activeBatch else { return nil }
        return binding(for: b)
    }

    // MARK: Reminders

    func addReminder(_ r: Reminder) {
        reminders.insert(r, at: 0)
        NotificationManager.shared.schedule(r)
        log(.reminderSet, "Reminder “\(r.type.rawValue)” set")
    }

    func removeReminder(_ r: Reminder) {
        reminders.removeAll { $0.id == r.id }
        NotificationManager.shared.cancel(r)
    }

    func toggleReminder(_ r: Reminder) {
        guard let idx = reminders.firstIndex(where: { $0.id == r.id }) else { return }
        reminders[idx].enabled.toggle()
        if reminders[idx].enabled { NotificationManager.shared.schedule(reminders[idx]) }
        else { NotificationManager.shared.cancel(reminders[idx]) }
    }

    // MARK: History

    func log(_ kind: HistoryKind, _ text: String) {
        history.insert(HistoryEvent(kind: kind, text: text), at: 0)
        if history.count > 200 { history = Array(history.prefix(200)) }
    }

    // MARK: Sample data

    func loadSample() {
        var b = Batch()
        b.title = "Wood Pheasants — Season A"
        b.species = .pheasant
        b.poultCount = 250
        b.placementDate = Calendar.current.date(byAdding: .day, value: -38, to: Date()) ?? Date()
        b.source = "Local game hatchery"
        b.notes = "Strong start, moved to rearing pen on schedule."
        b.stage = .rearing
        b.priority = .high
        b.densityLevel = .standard
        b.brooder = BrooderInfo(tempC: 34, density: 40, starterFeed: "Game starter 28%", days: 21, saved: true)
        b.rearing = RearingInfo(penArea: 70, densityPerM2: 3.6, shelterPerches: "Brushwood + perches", moveDate: Calendar.current.date(byAdding: .day, value: -17, to: Date()), saved: true)
        b.welfare = WelfareInfo(stockingDensity: 3.6, peckRisk: 2, bitsSpecs: true, enrichment: "Straw bales, greens, blocks", saved: true)
        b.protection = ProtectionInfo(topNetting: true, electricFence: true, groundPredators: "Fox, stoat", checksDone: 3, lastCheck: Date(), saved: true)
        b.feed = FeedInfo(phase: "Rearer crumb", protein: 22, water: "Ad-lib", dailyAmountG: 42, saved: true)
        b.release = ReleaseInfo(releasePen: "Larch wood 0.6 ha", softRelease: false, returnToFeed: true, date: Calendar.current.date(byAdding: .day, value: 12, to: Date()), saved: true)
        b.habitat = HabitatInfo(coverCrops: "Maize + kale strips", feedRides: "8 hoppers on rides", waterPoints: "4 drinkers", notes: "Cover established", saved: true)
        b.health = [HealthRecord(date: Date(), condition: "Bright, active", parasiteDisease: "None seen", treatment: "Preventive gut tonic", action: "Continue monitoring")]
        b.antiPeck = AntiPeckInfo(bitsSpecs: true, peckBlocks: true, greens: true, result: "No feather damage", saved: true)
        b.cost = CostSurvival(costPerBird: 3.8, survivalPct: 92, released: 0, currency: "£", saved: true)
        b.materials = MaterialEngine.buildList(b)
        b.layout = [
            LayoutItem(label: "Brooder", symbol: "flame.fill", xRel: 0.2, yRel: 0.25, colorHex: "#EE8A3A"),
            LayoutItem(label: "Rearing Pen", symbol: "square.grid.2x2.fill", xRel: 0.5, yRel: 0.5, colorHex: "#D99A36"),
            LayoutItem(label: "Release Pen", symbol: "tree.fill", xRel: 0.78, yRel: 0.72, colorHex: "#6E7A33")
        ]
        addBatch(b)
    }
}
