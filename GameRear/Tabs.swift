//
//  Tabs.swift
//  GameRear
//
//  The five tab hubs. Each routes to real functional screens.
//

import SwiftUI

// MARK: - Birds

struct BirdsTab: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.m) {
                    HubHeader(title: "Birds", subtitle: "Your game-bird batches")

                    // overview
                    if !store.batches.isEmpty {
                        overviewCard.padding(.horizontal, 20)
                    }

                    HStack(spacing: 12) {
                        NavigationLink(destination: BatchSetupView()) {
                            toolTile("New Batch", "plus.circle.fill", GR.action)
                        }.buttonStyle(PlainButtonStyle())
                        NavigationLink(destination: PenPhotoMarkupView()) {
                            toolTile("Pen Markup", "photo.on.rectangle.angled", GR.forest)
                        }.buttonStyle(PlainButtonStyle())
                    }
                    .padding(.horizontal, 20)

                    Text("Batches").font(.gr(18, .bold)).foregroundColor(GR.textPrimary)
                        .padding(.horizontal, 20)

                    if store.batches.isEmpty {
                        EmptyBatchPrompt()
                    } else {
                        VStack(spacing: 10) {
                            ForEach(store.batches) { b in
                                NavigationLink(destination: BatchDetailView(batchId: b.id)) {
                                    BatchCard(batch: b)
                                }
                                .buttonStyle(PlainButtonStyle())
                                .simultaneousGesture(TapGesture().onEnded { store.selectedBatchId = b.id })
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    Color.clear.frame(height: 20)
                }
                .padding(.top, 8)
            }
            .background(GR.bg.ignoresSafeArea())
            .navigationBarTitle("", displayMode: .inline)
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private var overviewCard: some View {
        let total = store.batches.reduce(0) { $0 + $1.poultCount }
        let active = store.batches.filter { $0.stage != .released }.count
        let avgSurvival = store.batches.isEmpty ? 0 :
            store.batches.reduce(0.0) { $0 + $1.cost.survivalPct } / Double(store.batches.count)
        return Card {
            HStack(spacing: 10) {
                StatChip(value: "\(store.batches.count)", label: "Batches", color: GR.primary)
                StatChip(value: "\(total)", label: "Birds", color: GR.forest)
                StatChip(value: "\(active)", label: "Active", color: GR.action)
                StatChip(value: Fmt.pct(avgSurvival), label: "Avg survival", color: GR.normal)
            }
        }
    }

    private func toolTile(_ title: String, _ icon: String, _ color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 24)).foregroundColor(color)
            Text(title).font(.gr(14, .semibold)).foregroundColor(GR.textPrimary)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 18)
        .background(GR.card).cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(GR.border, lineWidth: 1))
    }
}

struct BatchCard: View {
    let batch: Batch
    var body: some View {
        let s = StageEngine.assess(batch)
        let d = DensityEngine.evaluate(birdsPerM2: batch.welfare.stockingDensity,
                                       species: batch.species, stage: batch.stage,
                                       level: batch.densityLevel, userPeckPerception: batch.welfare.peckRisk)
        return Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: batch.species.icon).foregroundColor(GR.primary)
                    Text(batch.title).font(.gr(16, .bold)).foregroundColor(GR.textPrimary).lineLimit(1)
                    Spacer()
                    StatusPill(text: batch.stage.rawValue, color: GR.primary, icon: batch.stage.icon)
                }
                HStack(spacing: 14) {
                    Label("\(batch.poultCount)", systemImage: "number").font(.gr(12)).foregroundColor(GR.textSecondary)
                    Label("\(s.ageDays)d", systemImage: "calendar").font(.gr(12)).foregroundColor(GR.textSecondary)
                    Label(d.status.rawValue, systemImage: d.status.icon).font(.gr(12)).foregroundColor(d.status.color)
                    Spacer()
                    Circle().fill(batch.priority.color).frame(width: 9, height: 9)
                }
                ProgressView(value: s.progress)
                    .accentColor(GR.primary)
            }
        }
    }
}

// MARK: - Pens

struct PensTab: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 12) {
                    HubHeader(title: "Pens", subtitle: "Density, protection & layout")
                    BatchBar()
                    VStack(spacing: 10) {
                        HubToolRow(title: "Density & Welfare", subtitle: "Stocking density & feather-pecking risk",
                                   icon: "person.3.fill", tint: GR.attention) { DensityWelfareView() }
                        HubToolRow(title: "Predator & Netting", subtitle: "Net the pen, fence out predators",
                                   icon: "shield.fill", tint: GR.forest) { PredatorNettingView() }
                        HubToolRow(title: "Pen Photo Markup", subtitle: "Mark netting, shelter, feeders, weak spots",
                                   icon: "photo.on.rectangle.angled", tint: GR.primary) { PenPhotoMarkupView() }
                        HubToolRow(title: "Layout Board", subtitle: "Plan brooder, pens & release in one view",
                                   icon: "square.dashed", tint: GR.action) { LayoutBoardView() }
                        HubToolRow(title: "Material List", subtitle: "Full game-rearing equipment list",
                                   icon: "list.bullet.rectangle.portrait.fill", tint: GR.primary) { MaterialListView() }
                    }
                    .padding(.horizontal, 20)
                    Color.clear.frame(height: 20)
                }
                .padding(.top, 8)
            }
            .background(GR.bg.ignoresSafeArea())
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

// MARK: - Rearing

struct RearingTab: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 12) {
                    HubHeader(title: "Rearing", subtitle: "Brooder → pen, feed & health")
                    BatchBar()
                    VStack(spacing: 10) {
                        HubToolRow(title: "Brooder Phase", subtitle: "Brood poults warm & not crowded",
                                   icon: "flame.fill", tint: GR.action) { BrooderPhaseView() }
                        HubToolRow(title: "Rearing Pen", subtitle: "Move to the rearing pen with shelter",
                                   icon: "square.grid.2x2.fill", tint: GR.primary) { RearingPenView() }
                        HubToolRow(title: "Feed Phases", subtitle: "Right crumb for the age",
                                   icon: "leaf.fill", tint: GR.forest) { FeedPhasesView() }
                        HubToolRow(title: "Health Watch", subtitle: "Gapeworm & gut disease prevention",
                                   icon: "cross.case.fill", tint: GR.danger) { HealthWatchView() }
                        HubToolRow(title: "Anti-Peck & Enrichment", subtitle: "Bits, blocks & greens",
                                   icon: "eye.fill", tint: GR.attention) { AntiPeckView() }
                    }
                    .padding(.horizontal, 20)
                    Color.clear.frame(height: 20)
                }
                .padding(.top, 8)
            }
            .background(GR.bg.ignoresSafeArea())
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

// MARK: - Release

struct ReleaseTab: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 12) {
                    HubHeader(title: "Release", subtitle: "Soft release, habitat & economics")
                    BatchBar()
                    VStack(spacing: 10) {
                        HubToolRow(title: "Release Pen & Soft Release", subtitle: "Soft-release into the woods",
                                   icon: "tree.fill", tint: GR.forest) { ReleasePenSoftReleaseView() }
                        HubToolRow(title: "Cover & Habitat", subtitle: "Cover, feed rides & water",
                                   icon: "leaf.arrow.triangle.circlepath", tint: GR.normal) { CoverHabitatView() }
                        HubToolRow(title: "Cost & Survival", subtitle: "Cost per bird vs survival",
                                   icon: "chart.bar.fill", tint: GR.primary) { CostSurvivalView() }
                    }
                    .padding(.horizontal, 20)
                    Color.clear.frame(height: 20)
                }
                .padding(.top, 8)
            }
            .background(GR.bg.ignoresSafeArea())
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

// MARK: - Reports

struct ReportsTab: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 12) {
                    HubHeader(title: "Reports", subtitle: "Records, reminders & export")
                    BatchBar()
                    VStack(spacing: 10) {
                        HubToolRow(title: "Reports & Export", subtitle: "Build a clean report or PDF",
                                   icon: "doc.text.fill", tint: GR.primary) { ReportsExportView() }
                        HubToolRow(title: "Reminders Center", subtitle: "Stage moves, feed & protection nudges",
                                   icon: "bell.fill", tint: GR.action) { RemindersCenterView() }
                        HubToolRow(title: "Records Signoff", subtitle: "Record the season result & sign off",
                                   icon: "signature", tint: GR.forest) { RecordsSignoffView() }
                        HubToolRow(title: "History", subtitle: "Everything that happened",
                                   icon: "clock.arrow.circlepath", tint: GR.textSecondary) { HistoryView() }
                        HubToolRow(title: "Settings", subtitle: "Theme, units, currency & data",
                                   icon: "gearshape.fill", tint: GR.textSecondary) { SettingsView() }
                    }
                    .padding(.horizontal, 20)
                    Color.clear.frame(height: 20)
                }
                .padding(.top, 8)
            }
            .background(GR.bg.ignoresSafeArea())
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}
