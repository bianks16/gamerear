//
//  Screens_Reports.swift
//  GameRear
//
//  16 Reminders · 17 Records Signoff · 18 Reports & Export · History · Settings.
//

import SwiftUI

// MARK: - 16 Reminders Center

struct RemindersCenterView: View {
    @EnvironmentObject var store: AppStore
    @State private var type: ReminderType = .moveToPen
    @State private var when = Date().addingTimeInterval(3600)
    @State private var repeatRule: RepeatRule = .none
    @State private var toastMsg: String? = nil
    @State private var pending = 0

    var body: some View {
        ScreenScaffold("Reminders Center", subtitle: "Local nudges for stages and protection.") {
            Card {
                VStack(alignment: .leading, spacing: 14) {
                    ChipPicker(label: "Reminder Type", options: ReminderType.allCases, selection: $type) { $0.rawValue }
                    DatePicker("When", selection: $when, displayedComponents: [.date, .hourAndMinute])
                        .font(.grBody).accentColor(GR.primary)
                    if let b = store.activeBatch {
                        InfoRow(label: "Batch", value: b.title)
                    }
                    ChipPicker(label: "Repeat", options: RepeatRule.allCases, selection: $repeatRule) { $0.rawValue }
                }
            }

            HStack(spacing: 10) {
                PrimaryButton(title: "Add Reminder", icon: "bell.badge.fill") { addReminder() }
                SecondaryButton(title: "Clear Fields") { type = .moveToPen; repeatRule = .none }
            }

            Card {
                HStack {
                    Image(systemName: "bell.fill").foregroundColor(GR.primary)
                    Text("Scheduled system notifications: \(pending)")
                        .font(.gr(13, .semibold)).foregroundColor(GR.textPrimary)
                    Spacer()
                }
            }
            .onAppear { NotificationManager.shared.pendingCount { pending = $0 } }

            if store.reminders.isEmpty {
                Card { Text("No reminders yet.").font(.grBody).foregroundColor(GR.textSecondary) }
            } else {
                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader(title: "Your reminders (\(store.reminders.count))", icon: "list.bullet")
                        ForEach(store.reminders) { r in
                            HStack(spacing: 10) {
                                Image(systemName: r.type.icon).foregroundColor(r.enabled ? GR.primary : GR.textDisabled).frame(width: 24)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(r.type.rawValue).font(.gr(13, .semibold)).foregroundColor(GR.textPrimary)
                                    Text("\(Fmt.dateTimeStr(r.fireDate)) · \(r.repeatRule.rawValue)")
                                        .font(.gr(11)).foregroundColor(GR.textSecondary)
                                }
                                Spacer()
                                Toggle("", isOn: Binding(get: { r.enabled }, set: { _ in
                                    store.toggleReminder(r)
                                    NotificationManager.shared.pendingCount { pending = $0 }
                                })).labelsHidden().toggleStyle(SwitchToggleStyle(tint: GR.primary))
                                Button(action: {
                                    store.removeReminder(r)
                                    NotificationManager.shared.pendingCount { pending = $0 }
                                }) { Image(systemName: "trash").foregroundColor(GR.danger) }
                            }
                            .padding(.vertical, 3)
                        }
                    }
                }
            }

            NavigationLink(destination: ReportsExportView()) {
                Text("Open Reports").font(.gr(15, .semibold)).foregroundColor(GR.onWood)
                    .frame(maxWidth: .infinity).padding(.vertical, 13).background(GR.forestGradient).cornerRadius(13)
            }
        }
        .toast($toastMsg)
    }

    private func addReminder() {
        var r = Reminder()
        r.type = type; r.fireDate = when; r.repeatRule = repeatRule
        r.batchId = store.activeBatch?.id
        r.batchTitle = store.activeBatch?.title ?? ""
        store.addReminder(r)
        NotificationManager.shared.pendingCount { pending = $0 }
        toastMsg = "Reminder scheduled"
    }
}

// MARK: - 17 Records Signoff

struct RecordsSignoffView: View {
    @EnvironmentObject var store: AppStore
    @State private var toastMsg: String? = nil
    @State private var showShare = false
    @State private var pdfURL: URL? = nil

    var body: some View {
        BatchScreen("Records Signoff", subtitle: "Record the season result and sign off.") { batch in
            let b = batch.wrappedValue
            VStack(spacing: Space.m) {
                Card {
                    VStack(alignment: .leading, spacing: 14) {
                        InfoRow(label: "Batch", value: b.title)
                        FormField(label: "Reviewer", text: batch.signoff.reviewer, placeholder: "Your name")
                        ChipPicker(label: "Result", options: ["Pass", "Partial", "Fail"], selection: batch.signoff.result) { $0 }
                        ThemedTextEditor(label: "Comment", text: batch.signoff.comment)
                    }
                }

                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Signature").font(.grCaption).foregroundColor(GR.textSecondary)
                        SignaturePad(signatureData: batch.signoff.signature)
                    }
                }

                if b.signoff.saved, let d = b.signoff.date {
                    ResultBanner(status: .normal, title: "Signed off",
                                 detail: "\(b.signoff.reviewer.isEmpty ? "Reviewer" : b.signoff.reviewer) · \(Fmt.date(d)) · \(b.signoff.result)")
                }

                VStack(spacing: 10) {
                    PrimaryButton(title: "Approve Season", icon: "checkmark.seal.fill") {
                        batch.signoff.date.wrappedValue = Date()
                        batch.signoff.saved.wrappedValue = true
                        store.log(.signedOff, "Season signed off for “\(b.title)” — \(b.signoff.result)")
                        toastMsg = "Season approved"
                    }
                    HStack(spacing: 10) {
                        SecondaryButton(title: "Keep Record") { toastMsg = "Record kept" }
                        SecondaryButton(title: "Clear Fields") { batch.signoff.wrappedValue = SignoffRecord() }
                    }
                    NavigationLink(destination: ReportsExportView()) {
                        Text("Open Reports").font(.gr(15, .semibold)).foregroundColor(GR.onWood)
                            .frame(maxWidth: .infinity).padding(.vertical, 13).background(GR.forestGradient).cornerRadius(13)
                    }
                }
            }
        }
        .toast($toastMsg)
    }
}

// MARK: - 18 Reports & Export

struct ReportsExportView: View {
    @EnvironmentObject var store: AppStore
    @State private var options = ReportOptions()
    @State private var period = "This season"
    @State private var format = "PDF"
    @State private var toastMsg: String? = nil
    @State private var showShare = false
    @State private var pdfURL: URL? = nil
    @State private var generated = false

    var body: some View {
        BatchScreen("Reports & Export", subtitle: "Build a clean local report or PDF.") { batch in
            let b = batch.wrappedValue
            VStack(spacing: Space.m) {
                Card {
                    VStack(alignment: .leading, spacing: 14) {
                        InfoRow(label: "Batch", value: b.title)
                        ChipPicker(label: "Period", options: ["This season", "All time", "Last 30 days"], selection: $period) { $0 }
                        Text("Include Sections").font(.grCaption).foregroundColor(GR.textSecondary)
                        ToggleRow(title: "Stages & Density", icon: "person.3.fill", isOn: $options.includeStages)
                        ToggleRow(title: "Feed", icon: "leaf.fill", isOn: $options.includeFeed)
                        ToggleRow(title: "Protection", icon: "shield.fill", isOn: $options.includeProtection)
                        ToggleRow(title: "Release", icon: "tree.fill", isOn: $options.includeRelease)
                        ToggleRow(title: "Cost & Survival", icon: "chart.bar.fill", isOn: $options.includeEconomy)
                        ChipPicker(label: "Format", options: ["PDF", "Summary"], selection: $format) { $0 }
                        ThemedTextEditor(label: "Notes", text: $options.notes)
                    }
                }

                if generated {
                    reportPreview(b)
                }

                VStack(spacing: 10) {
                    PrimaryButton(title: "Generate Report", icon: "doc.text.magnifyingglass") {
                        generated = true
                        store.log(.reportGenerated, "Report generated for “\(b.title)”")
                        toastMsg = "Report generated"
                    }
                    ActionButton(title: "Export PDF", icon: "square.and.arrow.up") {
                        if let url = PDFExporter.generate(for: b, options: options) {
                            pdfURL = url; showShare = true
                            store.log(.reportGenerated, "PDF exported for “\(b.title)”")
                        } else { toastMsg = "Export failed" }
                    }
                    HStack(spacing: 10) {
                        SecondaryButton(title: "Share Locally") {
                            if let url = pdfURL ?? PDFExporter.generate(for: b, options: options) {
                                pdfURL = url; showShare = true
                            }
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showShare) {
            if let url = pdfURL { ShareSheet(items: [url]) }
        }
        .toast($toastMsg)
    }

    private func reportPreview(_ b: Batch) -> some View {
        let d = DensityEngine.evaluate(birdsPerM2: b.welfare.stockingDensity, species: b.species,
                                       stage: b.stage, level: b.densityLevel, userPeckPerception: b.welfare.peckRisk)
        let prot = PredatorProtectionEngine.evaluate(b.protection)
        let econ = CostSurvivalEngine.compute(b)
        let rel = SoftReleaseEngine.assess(b)
        return Card {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Report preview", icon: "doc.text.fill")
                InfoRow(label: "Species / count", value: "\(b.species.rawValue) · \(b.poultCount)")
                InfoRow(label: "Stage / age", value: "\(b.stage.rawValue) · \(b.ageDays)d")
                if options.includeStages {
                    InfoRow(label: "Peck risk", value: "\(d.peckRiskScore)/100 (\(d.status.rawValue))", valueColor: d.status.color)
                }
                if options.includeProtection {
                    InfoRow(label: "Protection", value: "\(prot.score)% (\(prot.status.rawValue))", valueColor: prot.status.color)
                }
                if options.includeRelease {
                    InfoRow(label: "Release readiness", value: "\(rel.score)%", valueColor: rel.ready ? GR.normal : GR.attention)
                }
                if options.includeEconomy {
                    InfoRow(label: "Survival", value: Fmt.pct(b.cost.survivalPct), valueColor: GR.normal)
                    InfoRow(label: "Cost/survivor", value: Fmt.money(econ.costPerSurvivor, b.cost.currency))
                }
            }
        }
    }
}

// MARK: - History

struct HistoryView: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        ScreenScaffold("History", subtitle: "Everything that happened, newest first.") {
            if store.history.isEmpty {
                Card { Text("No activity yet.").font(.grBody).foregroundColor(GR.textSecondary) }
            } else {
                ForEach(store.history) { e in
                    HStack(spacing: 12) {
                        ZStack {
                            Circle().fill(GR.primary.opacity(0.15)).frame(width: 38, height: 38)
                            Image(systemName: e.kind.icon).foregroundColor(GR.primary).font(.system(size: 15))
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(e.text).font(.gr(13, .medium)).foregroundColor(GR.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(Fmt.dateTimeStr(e.date)).font(.gr(11)).foregroundColor(GR.textSecondary)
                        }
                        Spacer()
                    }
                    .padding(12)
                    .background(GR.card).cornerRadius(12)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(GR.border, lineWidth: 1))
                }
                SecondaryButton(title: "Clear History") { store.history = [] }
            }
        }
    }
}
