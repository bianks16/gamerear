//
//  Screens_Rearing.swift
//  GameRear
//
//  03 Brooder · 04 Rearing Pen · 05 Density & Welfare · 07 Feed · 10 Health · 11 Anti-Peck.
//

import SwiftUI

// MARK: - 03 Brooder Phase

struct BrooderPhaseView: View {
    @EnvironmentObject var store: AppStore
    @State private var toastMsg: String? = nil

    var body: some View {
        BatchScreen("Brooder Phase", subtitle: "Brood poults warm and not crowded.") { batch in
            let brooderDensity = DensityEngine.evaluate(birdsPerM2: batch.wrappedValue.brooder.density,
                                                        species: batch.wrappedValue.species, stage: .brooder,
                                                        level: batch.wrappedValue.densityLevel)
            VStack(spacing: Space.m) {
                Card {
                    VStack(alignment: .leading, spacing: 14) {
                        InfoRow(label: "Batch", value: batch.wrappedValue.title)
                        NumberField(label: "Brooder Temp (°C)", value: batch.brooder.tempC, suffix: "°C")
                        NumberField(label: "Density (birds/m²)", value: batch.brooder.density, suffix: "/m²")
                        FormField(label: "Starter Feed", text: batch.brooder.starterFeed)
                        IntField(label: "Days in brooder", value: batch.brooder.days)
                    }
                }

                DensityBar(ratio: brooderDensity.ratio)
                ResultBanner(status: brooderDensity.status,
                             title: "Brooder density \(brooderDensity.status.rawValue)",
                             detail: brooderDensity.advice)

                SaveRow(saveTitle: "Save Brooder", keepTitle: "Keep Brooder",
                        openTitle: "Open Rearing Pen", openDest: { RearingPenView() },
                        onSave: {
                            batch.wrappedValue.brooder.saved = true
                            store.log(.batchUpdated, "Brooder phase saved for “\(batch.wrappedValue.title)”")
                            toastMsg = "Brooder saved"
                        },
                        onKeep: { toastMsg = "Kept" },
                        onClear: { batch.wrappedValue.brooder = BrooderInfo() })
            }
        }
        .toast($toastMsg)
    }
}

// MARK: - 04 Rearing Pen

struct RearingPenView: View {
    @EnvironmentObject var store: AppStore
    @State private var toastMsg: String? = nil

    var body: some View {
        BatchScreen("Rearing Pen", subtitle: "Move to the rearing pen with shelter.") { batch in
            let b = batch.wrappedValue
            let density = DensityEngine.evaluate(birdsPerM2: b.rearing.densityPerM2, species: b.species,
                                                 stage: .rearing, level: b.densityLevel)
            let recArea = Double(b.poultCount) * StageEngine.areaPerBird(species: b.species, stage: .rearing, level: b.densityLevel)
            VStack(spacing: Space.m) {
                Card {
                    VStack(alignment: .leading, spacing: 14) {
                        InfoRow(label: "Batch", value: b.title)
                        NumberField(label: "Pen Area (m²)", value: batch.rearing.penArea, suffix: "m²")
                        NumberField(label: "Density per m²", value: batch.rearing.densityPerM2, suffix: "/m²")
                        FormField(label: "Shelter / Perches", text: batch.rearing.shelterPerches)
                        DatePicker("Move Date",
                                   selection: Binding(get: { b.rearing.moveDate ?? Date() },
                                                      set: { batch.rearing.moveDate.wrappedValue = $0 }),
                                   displayedComponents: .date)
                            .font(.grBody).accentColor(GR.primary)
                    }
                }

                Card {
                    VStack(alignment: .leading, spacing: 6) {
                        InfoRow(label: "Recommended area", value: Fmt.area(recArea, metric: true))
                        InfoRow(label: "Your pen area", value: Fmt.area(b.rearing.penArea, metric: true),
                                valueColor: b.rearing.penArea >= recArea ? GR.normal : GR.attention)
                    }
                }

                DensityBar(ratio: density.ratio)
                ResultBanner(status: density.status,
                             title: "Space & density \(density.status.rawValue)",
                             detail: density.advice)

                SaveRow(saveTitle: "Save Rearing", keepTitle: "Keep Rearing",
                        openTitle: "Open Density & Welfare", openDest: { DensityWelfareView() },
                        onSave: {
                            batch.rearing.saved.wrappedValue = true
                            batch.stage.wrappedValue = .rearing
                            batch.welfare.stockingDensity.wrappedValue = b.rearing.densityPerM2
                            store.log(.stageChanged, "Moved “\(b.title)” to rearing pen")
                            toastMsg = "Rearing saved"
                        },
                        onKeep: { toastMsg = "Kept" },
                        onClear: { batch.rearing.wrappedValue = RearingInfo() })
            }
        }
        .toast($toastMsg)
    }
}

// MARK: - 05 Density & Welfare

struct DensityWelfareView: View {
    @EnvironmentObject var store: AppStore
    @State private var toastMsg: String? = nil

    var body: some View {
        BatchScreen("Density & Welfare", subtitle: "Manage density and feather-pecking.") { batch in
            let b = batch.wrappedValue
            let d = DensityEngine.evaluate(birdsPerM2: b.welfare.stockingDensity, species: b.species,
                                           stage: b.stage, level: b.densityLevel,
                                           userPeckPerception: b.welfare.peckRisk)
            let anti = AntiPeckEngine.evaluate(b.antiPeck, densityRisk: d.peckRiskScore)
            VStack(spacing: Space.m) {
                Card {
                    VStack(alignment: .leading, spacing: 14) {
                        InfoRow(label: "Batch", value: b.title)
                        ChipPicker(label: "Density Level", options: DensityLevel.allCases, selection: batch.densityLevel) { $0.rawValue }
                        NumberField(label: "Stocking Density (birds/m²)", value: batch.welfare.stockingDensity, suffix: "/m²")
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Peck Risk (observed): \(b.welfare.peckRisk)").font(.grCaption).foregroundColor(GR.textSecondary)
                            Slider(value: Binding(get: { Double(b.welfare.peckRisk) },
                                                  set: { batch.welfare.peckRisk.wrappedValue = Int($0) }),
                                   in: 1...5, step: 1).accentColor(GR.attention)
                        }
                        ToggleRow(title: "Bits / Specs fitted", icon: "eyeglasses", isOn: batch.welfare.bitsSpecs)
                        FormField(label: "Enrichment", text: batch.welfare.enrichment)
                    }
                }

                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: "Peck risk", icon: "exclamationmark.triangle.fill")
                        HStack(spacing: 10) {
                            StatChip(value: "\(d.peckRiskScore)", label: "Risk /100", color: d.status.color)
                            StatChip(value: Fmt.num(d.recommendedPerM2, 1), label: "Rec /m²", color: GR.primary)
                            StatChip(value: "\(anti.mitigation)", label: "Mitigation", color: anti.status.color)
                        }
                        DensityBar(ratio: d.ratio)
                    }
                }

                ResultBanner(status: d.status, title: "Welfare \(d.status.rawValue)", detail: d.advice)

                SaveRow(saveTitle: "Assess Welfare", keepTitle: "Keep Welfare",
                        openTitle: "Open Predator & Netting", openDest: { PredatorNettingView() },
                        onSave: {
                            batch.welfare.saved.wrappedValue = true
                            store.log(.batchUpdated, "Welfare assessed for “\(b.title)” — \(d.status.rawValue)")
                            toastMsg = "Welfare assessed"
                        },
                        onKeep: { toastMsg = "Kept" },
                        onClear: { batch.welfare.wrappedValue = WelfareInfo() })
            }
        }
        .toast($toastMsg)
    }
}

// MARK: - 07 Feed Phases

struct FeedPhasesView: View {
    @EnvironmentObject var store: AppStore
    @State private var toastMsg: String? = nil

    var body: some View {
        BatchScreen("Feed Phases", subtitle: "Feed the right crumb for the age.") { batch in
            let b = batch.wrappedValue
            let f = FeedPhaseEngine.assess(b)
            let preset = SpeciesPresets.preset(for: b.species)
            VStack(spacing: Space.m) {
                Card {
                    VStack(alignment: .leading, spacing: 14) {
                        InfoRow(label: "Batch", value: b.title)
                        InfoRow(label: "Age", value: "\(b.ageDays) days")
                        FormField(label: "Feed Phase", text: batch.feed.phase)
                        NumberField(label: "Protein (%)", value: batch.feed.protein, suffix: "%")
                        FormField(label: "Water", text: batch.feed.water)
                        NumberField(label: "Daily Amount (g/bird)", value: batch.feed.dailyAmountG, suffix: "g")
                    }
                }

                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader(title: "Phase plan", icon: "leaf.fill")
                        ForEach(Array(preset.feedPhases.enumerated()), id: \.offset) { pair in
                            let p = pair.element
                            let current = b.ageDays >= p.startDay && b.ageDays < p.endDay
                            HStack {
                                Image(systemName: current ? "largecircle.fill.circle" : "circle")
                                    .foregroundColor(current ? GR.primary : GR.textDisabled)
                                Text(p.name).font(.gr(13, current ? .bold : .regular))
                                    .foregroundColor(current ? GR.textPrimary : GR.textSecondary)
                                Spacer()
                                Text("d\(p.startDay)–\(p.endDay == 999 ? "＋" : "\(p.endDay)") · \(Int(p.protein))%")
                                    .font(.gr(11)).foregroundColor(GR.textSecondary)
                            }
                        }
                    }
                }

                Card {
                    InfoRow(label: "Daily feed (batch)", value: "\(Fmt.num(FeedPhaseEngine.dailyFeedKg(b), 1)) kg/day",
                            valueColor: GR.forest)
                }

                ResultBanner(status: f.changeDue ? .attention : .normal,
                             title: f.changeDue ? "Feed change due" : "Feed on track", detail: f.advice)

                SaveRow(saveTitle: "Save Feed", keepTitle: "Keep Feed",
                        openTitle: "Open Release Pen", openDest: { ReleasePenSoftReleaseView() },
                        onSave: {
                            batch.feed.saved.wrappedValue = true
                            store.log(.feedSaved, "Feed saved for “\(b.title)”")
                            toastMsg = "Feed saved"
                        },
                        onKeep: {
                            batch.feed.phase.wrappedValue = f.recommendedPhase
                            batch.feed.protein.wrappedValue = f.recommendedProtein
                            batch.feed.dailyAmountG.wrappedValue = f.recommendedDailyG
                            toastMsg = "Applied recommended phase"
                        },
                        onClear: { batch.feed.wrappedValue = FeedInfo() })
            }
        }
        .toast($toastMsg)
    }
}

// MARK: - 10 Health Watch

struct HealthWatchView: View {
    @EnvironmentObject var store: AppStore
    @State private var toastMsg: String? = nil
    @State private var draft = HealthRecord()

    var body: some View {
        BatchScreen("Health Watch", subtitle: "Watch for gapeworm and gut disease.") { batch in
            let b = batch.wrappedValue
            VStack(spacing: Space.m) {
                Card {
                    VStack(alignment: .leading, spacing: 14) {
                        InfoRow(label: "Batch", value: b.title)
                        FormField(label: "Condition", text: $draft.condition, placeholder: "Bright / dull / gaping…")
                        FormField(label: "Parasites / Disease", text: $draft.parasiteDisease, placeholder: "Gapeworm, coccidiosis…")
                        FormField(label: "Treatment", text: $draft.treatment, placeholder: "Wormer, coccidiostat…")
                        FormField(label: "Action", text: $draft.action, placeholder: "Next step")
                    }
                }

                if !b.health.isEmpty {
                    Card {
                        VStack(alignment: .leading, spacing: 8) {
                            SectionHeader(title: "Health log (\(b.health.count))", icon: "cross.case.fill")
                            ForEach(b.health) { h in
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack {
                                        Text(h.condition.isEmpty ? "Check" : h.condition)
                                            .font(.gr(13, .semibold)).foregroundColor(GR.textPrimary)
                                        Spacer()
                                        Text(Fmt.date(h.date)).font(.gr(11)).foregroundColor(GR.textSecondary)
                                    }
                                    if !h.parasiteDisease.isEmpty {
                                        Text("⚠︎ \(h.parasiteDisease)").font(.gr(12)).foregroundColor(GR.danger)
                                    }
                                    if !h.treatment.isEmpty {
                                        Text("Rx: \(h.treatment)").font(.gr(12)).foregroundColor(GR.textSecondary)
                                    }
                                }
                                .padding(.vertical, 4)
                                Divider().background(GR.divider)
                            }
                        }
                    }
                }

                SaveRow(saveTitle: "Save Health", keepTitle: "Keep Health",
                        openTitle: "Open Anti-Peck", openDest: { AntiPeckView() },
                        onSave: {
                            var rec = draft; rec.date = Date()
                            batch.health.wrappedValue.insert(rec, at: 0)
                            store.log(.healthLogged, "Health logged for “\(b.title)”")
                            draft = HealthRecord()
                            toastMsg = "Health logged"
                        },
                        onKeep: { toastMsg = "Kept" },
                        onClear: { draft = HealthRecord() })
            }
        }
        .toast($toastMsg)
    }
}

// MARK: - 11 Anti-Peck & Enrichment

struct AntiPeckView: View {
    @EnvironmentObject var store: AppStore
    @State private var toastMsg: String? = nil

    var body: some View {
        BatchScreen("Anti-Peck & Enrichment", subtitle: "Reduce pecking with bits and enrichment.") { batch in
            let b = batch.wrappedValue
            let d = DensityEngine.evaluate(birdsPerM2: b.welfare.stockingDensity, species: b.species,
                                           stage: b.stage, level: b.densityLevel,
                                           userPeckPerception: b.welfare.peckRisk)
            let anti = AntiPeckEngine.evaluate(b.antiPeck, densityRisk: d.peckRiskScore)
            VStack(spacing: Space.m) {
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        InfoRow(label: "Batch", value: b.title)
                        ToggleRow(title: "Bits / Specs", subtitle: "Physical anti-cannibalism", icon: "eyeglasses", isOn: batch.antiPeck.bitsSpecs)
                        ToggleRow(title: "Peck Blocks", subtitle: "Redirect pecking", icon: "cube.fill", isOn: batch.antiPeck.peckBlocks)
                        ToggleRow(title: "Greens", subtitle: "Forage & distraction", icon: "leaf.fill", isOn: batch.antiPeck.greens)
                        FormField(label: "Result", text: batch.antiPeck.result, placeholder: "Feather condition")
                    }
                }

                Card {
                    HStack(spacing: 10) {
                        StatChip(value: "\(anti.mitigation)", label: "Mitigation", color: anti.status.color)
                        StatChip(value: "\(d.peckRiskScore)", label: "Density risk", color: d.status.color)
                    }
                }

                ResultBanner(status: anti.status, title: "Pecking control \(anti.status.rawValue)", detail: anti.advice)

                SaveRow(saveTitle: "Save Anti-Peck", keepTitle: "Keep Anti-Peck",
                        openTitle: "Open Cost & Survival", openDest: { CostSurvivalView() },
                        onSave: {
                            batch.antiPeck.saved.wrappedValue = true
                            batch.welfare.bitsSpecs.wrappedValue = b.antiPeck.bitsSpecs
                            store.log(.batchUpdated, "Anti-peck saved for “\(b.title)”")
                            toastMsg = "Anti-peck saved"
                        },
                        onKeep: { toastMsg = "Kept" },
                        onClear: { batch.antiPeck.wrappedValue = AntiPeckInfo() })
            }
        }
        .toast($toastMsg)
    }
}
