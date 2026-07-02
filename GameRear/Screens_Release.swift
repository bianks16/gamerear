//
//  Screens_Release.swift
//  GameRear
//
//  06 Predator & Netting · 08 Release & Soft Release · 09 Cover & Habitat · 12 Cost & Survival.
//

import SwiftUI

// MARK: - 06 Predator & Netting

struct PredatorNettingView: View {
    @EnvironmentObject var store: AppStore
    @State private var toastMsg: String? = nil

    var body: some View {
        BatchScreen("Predator & Netting", subtitle: "Net the pen and fence out predators.") { batch in
            let b = batch.wrappedValue
            let p = PredatorProtectionEngine.evaluate(b.protection)
            VStack(spacing: Space.m) {
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        InfoRow(label: "Batch", value: b.title)
                        ToggleRow(title: "Top Netting", subtitle: "Birds of prey & escapes", icon: "grid", isOn: batch.protection.topNetting)
                        ToggleRow(title: "Electric Fence", subtitle: "Foxes & mustelids", icon: "bolt.fill", isOn: batch.protection.electricFence)
                        FormField(label: "Ground Predators", text: batch.protection.groundPredators)
                    }
                }

                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            ProgressRing(progress: Double(p.score) / 100, color: p.status.color, size: 80, label: "Protected")
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Checks logged: \(b.protection.checksDone)").font(.grBody).foregroundColor(GR.textPrimary)
                                Button(action: {
                                    batch.protection.checksDone.wrappedValue += 1
                                    batch.protection.lastCheck.wrappedValue = Date()
                                    toastMsg = "Perimeter check logged"
                                }) {
                                    Label("Log a check", systemImage: "checkmark.shield.fill")
                                        .font(.gr(13, .semibold)).foregroundColor(GR.forest)
                                }
                                if let last = b.protection.lastCheck {
                                    Text("Last: \(Fmt.date(last))").font(.gr(11)).foregroundColor(GR.textSecondary)
                                }
                            }
                            Spacer()
                        }
                        if !p.gaps.isEmpty {
                            ForEach(Array(p.gaps.enumerated()), id: \.offset) { pair in
                                Text("• \(pair.element)").font(.gr(12)).foregroundColor(GR.danger)
                            }
                        }
                    }
                }

                ResultBanner(status: p.status, title: "Protection \(p.status.rawValue)", detail: p.advice)

                SaveRow(saveTitle: "Save Protection", keepTitle: "Keep Protection",
                        openTitle: "Open Feed Phases", openDest: { FeedPhasesView() },
                        onSave: {
                            batch.protection.saved.wrappedValue = true
                            store.log(.protectionSaved, "Protection \(p.score)% for “\(b.title)”")
                            toastMsg = "Protection saved"
                        },
                        onKeep: { toastMsg = "Kept" },
                        onClear: { batch.protection.wrappedValue = ProtectionInfo() })
            }
        }
        .toast($toastMsg)
    }
}

// MARK: - 08 Release Pen & Soft Release

struct ReleasePenSoftReleaseView: View {
    @EnvironmentObject var store: AppStore
    @State private var toastMsg: String? = nil

    var body: some View {
        BatchScreen("Release & Soft Release", subtitle: "Soft-release into the woods.") { batch in
            let b = batch.wrappedValue
            let r = SoftReleaseEngine.assess(b)
            VStack(spacing: Space.m) {
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        InfoRow(label: "Batch", value: b.title)
                        FormField(label: "Release Pen", text: batch.release.releasePen)
                        ToggleRow(title: "Soft Release", subtitle: "Gradual, pop-holes opened", icon: "wind", isOn: batch.release.softRelease)
                        ToggleRow(title: "Return to Feed", subtitle: "Keep feeding inside the pen", icon: "leaf.fill", isOn: batch.release.returnToFeed)
                        DatePicker("Release Date",
                                   selection: Binding(get: { b.release.date ?? Date() },
                                                      set: { batch.release.date.wrappedValue = $0 }),
                                   displayedComponents: .date).font(.grBody).accentColor(GR.primary)
                    }
                }

                Card {
                    HStack(spacing: 14) {
                        ProgressRing(progress: Double(r.score) / 100,
                                     color: r.ready ? GR.normal : GR.attention, size: 84, label: "Ready")
                        VStack(alignment: .leading, spacing: 6) {
                            Text(r.ready ? "Ready for soft release" : "Not ready yet")
                                .font(.gr(15, .bold)).foregroundColor(r.ready ? GR.normal : GR.attention)
                            Text("Suggested: \(Fmt.date(r.suggestedDate))").font(.gr(12)).foregroundColor(GR.textSecondary)
                        }
                        Spacer()
                    }
                }

                if !r.reasons.isEmpty {
                    Card {
                        VStack(alignment: .leading, spacing: 6) {
                            SectionHeader(title: "Before release", icon: "checklist")
                            ForEach(Array(r.reasons.enumerated()), id: \.offset) { pair in
                                Text("• \(pair.element)").font(.gr(12)).foregroundColor(GR.textSecondary)
                            }
                        }
                    }
                }

                ResultBanner(status: r.ready ? .normal : .attention,
                             title: "Soft release plan", detail: r.advice)

                SaveRow(saveTitle: "Save Release", keepTitle: "Keep Release",
                        openTitle: "Open Cover & Habitat", openDest: { CoverHabitatView() },
                        onSave: {
                            batch.release.saved.wrappedValue = true
                            if b.release.softRelease { batch.stage.wrappedValue = .releasePen }
                            store.log(.releaseSaved, "Release plan saved for “\(b.title)”")
                            toastMsg = "Release saved"
                        },
                        onKeep: { toastMsg = "Kept" },
                        onClear: { batch.release.wrappedValue = ReleaseInfo() })
            }
        }
        .toast($toastMsg)
    }
}

// MARK: - 09 Cover & Habitat

struct CoverHabitatView: View {
    @EnvironmentObject var store: AppStore
    @State private var toastMsg: String? = nil

    var body: some View {
        BatchScreen("Cover & Habitat", subtitle: "Provide cover, feed rides and water.") { batch in
            let b = batch.wrappedValue
            VStack(spacing: Space.m) {
                Card {
                    VStack(alignment: .leading, spacing: 14) {
                        InfoRow(label: "Batch", value: b.title)
                        FormField(label: "Cover Crops", text: batch.habitat.coverCrops)
                        FormField(label: "Feed Rides", text: batch.habitat.feedRides)
                        FormField(label: "Water Points", text: batch.habitat.waterPoints)
                        ThemedTextEditor(label: "Notes", text: batch.habitat.notes)
                    }
                }

                ResultBanner(status: b.habitat.saved ? .normal : .attention,
                             title: "Woodland holding",
                             detail: "Good cover, feed rides and water keep released birds in the area and lift survival.")

                SaveRow(saveTitle: "Save Habitat", keepTitle: "Keep Habitat",
                        openTitle: "Open Health Watch", openDest: { HealthWatchView() },
                        onSave: {
                            batch.habitat.saved.wrappedValue = true
                            store.log(.batchUpdated, "Habitat saved for “\(b.title)”")
                            toastMsg = "Habitat saved"
                        },
                        onKeep: { toastMsg = "Kept" },
                        onClear: { batch.habitat.wrappedValue = HabitatInfo() })
            }
        }
        .toast($toastMsg)
    }
}

// MARK: - 12 Cost & Survival

struct CostSurvivalView: View {
    @EnvironmentObject var store: AppStore
    @State private var toastMsg: String? = nil

    var body: some View {
        BatchScreen("Cost & Survival", subtitle: "Track cost per bird and survival.") { batch in
            let b = batch.wrappedValue
            let e = CostSurvivalEngine.compute(b)
            VStack(spacing: Space.m) {
                Card {
                    VStack(alignment: .leading, spacing: 14) {
                        InfoRow(label: "Batch", value: b.title)
                        NumberField(label: "Cost per Bird", value: batch.cost.costPerBird)
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Survival: \(Int(b.cost.survivalPct))%").font(.grCaption).foregroundColor(GR.textSecondary)
                            Slider(value: batch.cost.survivalPct, in: 0...100, step: 1)
                                .accentColor(b.cost.survivalPct >= 85 ? GR.normal : GR.attention)
                        }
                        IntField(label: "Released", value: batch.cost.released)
                        FormField(label: "Currency", text: batch.cost.currency)
                    }
                }

                Card {
                    HStack(spacing: 10) {
                        StatChip(value: Fmt.money(e.totalCost, b.cost.currency), label: "Total cost", color: GR.primary)
                        StatChip(value: "\(e.survivors)", label: "Survivors", color: GR.normal)
                        StatChip(value: Fmt.money(e.costPerSurvivor, b.cost.currency), label: "Per survivor", color: GR.action)
                    }
                }
                Card {
                    HStack(spacing: 10) {
                        StatChip(value: Fmt.pct(e.releasedPct), label: "Released %", color: GR.forest)
                        StatChip(value: Fmt.pct(b.cost.survivalPct), label: "Survival %", color: GR.normal)
                    }
                }

                ResultBanner(status: b.cost.survivalPct >= 85 ? .normal : (b.cost.survivalPct >= 70 ? .attention : .danger),
                             title: "Economics", detail: e.advice)

                SaveRow(saveTitle: "Calculate", saveIcon: "function", keepTitle: "Keep Stats",
                        openTitle: "Open Batch Detail", openDest: { BatchDetailView(batchId: b.id) },
                        onSave: {
                            batch.cost.saved.wrappedValue = true
                            store.log(.batchUpdated, "Cost & survival computed for “\(b.title)”")
                            toastMsg = "Calculated"
                        },
                        onKeep: { toastMsg = "Kept" },
                        onClear: { batch.cost.wrappedValue = CostSurvival() })
            }
        }
        .toast($toastMsg)
    }
}
