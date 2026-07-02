//
//  Screens_Batch.swift
//  GameRear
//
//  01 Batch Setup · 02 Pen Photo Markup · 14 Batch Detail.
//

import SwiftUI

// MARK: - 01 Batch Setup

struct BatchSetupView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.presentationMode) var presentationMode

    @State private var batch = Batch()
    @State private var toastMsg: String? = nil
    @State private var goBrooder = false

    var body: some View {
        ScreenScaffold("Batch Setup", subtitle: "Add the batch, species and date.") {
            PhotoStrip(photos: $batch.photos)

            Card {
                VStack(alignment: .leading, spacing: 14) {
                    FormField(label: "Batch", text: $batch.title, placeholder: "Batch name")
                    ChipPicker(label: "Species", options: Species.allCases, selection: $batch.species) { $0.rawValue }
                    IntField(label: "Poult Count", value: $batch.poultCount)
                    DatePicker("Placement Date", selection: $batch.placementDate, displayedComponents: .date)
                        .font(.grBody).accentColor(GR.primary)
                    FormField(label: "Source", text: $batch.source, placeholder: "Hatchery / supplier")
                    ChipPicker(label: "Priority", options: Priority.allCases, selection: $batch.priority) { $0.rawValue }
                    ThemedTextEditor(label: "Notes", text: $batch.notes)
                }
            }

            ResultBanner(status: .normal, title: "Foundation for stages",
                         detail: "This sets the base for density, feed and release planning.")

            VStack(spacing: 10) {
                PrimaryButton(title: "Lock Batch", icon: "lock.fill") { lockBatch() }
                HStack(spacing: 10) {
                    SecondaryButton(title: "Keep Batch") { saveBatch(lock: false) }
                    SecondaryButton(title: "Clear Fields") { batch = Batch() }
                }
                NavigationLink(destination: BrooderPhaseView(), isActive: $goBrooder) { EmptyView() }
                WoodButton(title: "Open Brooder Phase", icon: "flame.fill") {
                    saveBatch(lock: false); goBrooder = true
                }
            }
        }
        .toast($toastMsg)
    }

    private func lockBatch() {
        batch.locked = true
        saveBatch(lock: true)
        toastMsg = "Batch locked"
    }

    private func saveBatch(lock: Bool) {
        if let existing = store.batches.first(where: { $0.id == batch.id }) {
            _ = existing
            store.update(batch)
        } else {
            store.addBatch(batch)
        }
        store.selectedBatchId = batch.id
        if !lock { toastMsg = "Batch saved" }
    }
}

// MARK: - 02 Pen Photo Markup

struct PenPhotoMarkupView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        Group {
            if let binding = store.activeBinding() {
                PenMarkupForm(batch: binding)
            } else {
                ScreenScaffold("Pen Photo Markup") { EmptyBatchPrompt() }
            }
        }
    }
}

private struct PenMarkupForm: View {
    @Binding var batch: Batch
    @EnvironmentObject var store: AppStore
    @State private var showPicker = false
    @State private var draftImage: Data? = nil
    @State private var severity = 2
    @State private var caption = ""
    @State private var kind = "Netting"
    @State private var tapPoint = CGPoint(x: 0.5, y: 0.5)
    @State private var toastMsg: String? = nil

    private let kinds = ["Netting", "Shelter", "Feeder", "Weak spot"]

    var body: some View {
        ScreenScaffold("Pen Photo Markup", subtitle: "Photo the pens and mark netting and shelter.") {
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Batch: \(batch.title)").font(.grCaption).foregroundColor(GR.textSecondary)

                    // photo canvas with tap-to-place marker
                    ZStack {
                        if let d = draftImage, let img = UIImage(data: d) {
                            GeometryReader { geo in
                                ZStack {
                                    Image(uiImage: img).resizable().scaledToFill()
                                        .frame(width: geo.size.width, height: geo.size.height).clipped()
                                    // existing markups
                                    ForEach(batch.markups) { m in
                                        markerDot(severity: m.severity)
                                            .position(x: geo.size.width * CGFloat(m.xRel),
                                                      y: geo.size.height * CGFloat(m.yRel))
                                    }
                                    // draft marker
                                    markerDot(severity: severity)
                                        .position(x: geo.size.width * tapPoint.x, y: geo.size.height * tapPoint.y)
                                }
                                .contentShape(Rectangle())
                                .gesture(DragGesture(minimumDistance: 0).onEnded { v in
                                    tapPoint = CGPoint(x: max(0, min(1, v.location.x / geo.size.width)),
                                                       y: max(0, min(1, v.location.y / geo.size.height)))
                                })
                            }
                            .frame(height: 220).cornerRadius(12)
                        } else {
                            Button(action: { showPicker = true }) {
                                VStack(spacing: 8) {
                                    Image(systemName: "photo.badge.plus").font(.system(size: 34))
                                    Text("Add Photo").font(.gr(14, .semibold))
                                }
                                .foregroundColor(GR.primary)
                                .frame(maxWidth: .infinity).frame(height: 180)
                                .background(GR.bgSecondary).cornerRadius(12)
                            }
                        }
                    }
                    if draftImage != nil {
                        Text("Tap the photo to place the marker").font(.gr(11)).foregroundColor(GR.textDisabled)
                    }
                }
            }

            Card {
                VStack(alignment: .leading, spacing: 14) {
                    ChipPicker(label: "Mark Area", options: kinds, selection: $kind) { $0 }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Severity: \(severity)").font(.grCaption).foregroundColor(GR.textSecondary)
                        Slider(value: Binding(get: { Double(severity) }, set: { severity = Int($0) }), in: 1...5, step: 1)
                            .accentColor(severity >= 4 ? GR.danger : GR.primary)
                    }
                    FormField(label: "Caption", text: $caption, placeholder: "What is it?")
                }
            }

            if !batch.markups.isEmpty {
                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader(title: "Pins (\(batch.markups.count))", icon: "mappin.and.ellipse")
                        ForEach(batch.markups) { m in
                            HStack {
                                markerDot(severity: m.severity).frame(width: 16, height: 16)
                                Text(m.kind).font(.gr(13, .semibold)).foregroundColor(GR.textPrimary)
                                Text(m.caption).font(.gr(12)).foregroundColor(GR.textSecondary).lineLimit(1)
                                Spacer()
                                Button(action: { batch.markups.removeAll { $0.id == m.id } }) {
                                    Image(systemName: "trash").foregroundColor(GR.danger)
                                }
                            }
                        }
                    }
                }
            }

            VStack(spacing: 10) {
                PrimaryButton(title: "Pin Markup", icon: "mappin") { pin() }
                HStack(spacing: 10) {
                    SecondaryButton(title: "Keep Markup") { toastMsg = "Markups saved" }
                    SecondaryButton(title: "Clear Fields") { caption = ""; severity = 2 }
                }
                NavigationLink(destination: BrooderPhaseView()) {
                    Text("Open Brooder Phase").font(.gr(15, .semibold)).foregroundColor(GR.onWood)
                        .frame(maxWidth: .infinity).padding(.vertical, 13).background(GR.forestGradient).cornerRadius(13)
                }
            }
        }
        .sheet(isPresented: $showPicker) {
            ImagePicker { img in draftImage = img.compressed() }
        }
        .toast($toastMsg)
    }

    private func pin() {
        guard draftImage != nil else { toastMsg = "Add a photo first"; return }
        var m = PenMarkup()
        m.photo = draftImage
        m.xRel = Double(tapPoint.x); m.yRel = Double(tapPoint.y)
        m.severity = severity; m.caption = caption; m.kind = kind
        batch.markups.append(m)
        if batch.photos.isEmpty, let d = draftImage { batch.photos.append(d) }
        caption = ""
        toastMsg = "Marker pinned"
    }

    private func markerDot(severity: Int) -> some View {
        let color: Color = severity >= 4 ? GR.danger : (severity >= 3 ? GR.attention : GR.action)
        return ZStack {
            Circle().fill(color.opacity(0.3)).frame(width: 26, height: 26)
            Circle().fill(color).frame(width: 14, height: 14)
            Circle().stroke(Color.white, lineWidth: 2).frame(width: 14, height: 14)
        }
    }
}

// MARK: - 14 Batch Detail

struct BatchDetailView: View {
    @EnvironmentObject var store: AppStore
    let batchId: UUID
    @State private var toastMsg: String? = nil

    private var batchBinding: Binding<Batch>? {
        guard let b = store.batches.first(where: { $0.id == batchId }) else { return nil }
        return store.binding(for: b)
    }

    var body: some View {
        Group {
            if let binding = batchBinding {
                content(binding)
            } else {
                ScreenScaffold("Batch Detail") { EmptyBatchPrompt() }
            }
        }
    }

    private func content(_ batch: Binding<Batch>) -> some View {
        let b = batch.wrappedValue
        let stage = StageEngine.assess(b)
        let econ = CostSurvivalEngine.compute(b)
        let prot = PredatorProtectionEngine.evaluate(b.protection)
        return ScreenScaffold(b.title, subtitle: "Everything about this batch in one card.") {
            // passport header
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: b.species.icon).font(.system(size: 22)).foregroundColor(GR.primary)
                        VStack(alignment: .leading) {
                            Text(b.title).font(.gr(18, .bold)).foregroundColor(GR.textPrimary)
                            Text("\(b.species.rawValue) · \(b.poultCount) birds · \(stage.ageDays)d")
                                .font(.gr(12)).foregroundColor(GR.textSecondary)
                        }
                        Spacer()
                        StatusPill(text: b.stage.rawValue, color: GR.primary, icon: b.stage.icon)
                    }
                    if let img = b.photos.first.flatMap({ UIImage(data: $0) }) {
                        Image(uiImage: img).resizable().scaledToFill().frame(height: 140).clipped().cornerRadius(12)
                    }
                    ProgressView(value: stage.progress).accentColor(GR.primary)
                    Text("Stage progress · next: \(stage.nextStage?.rawValue ?? "Released")")
                        .font(.gr(11)).foregroundColor(GR.textSecondary)
                }
            }

            HStack(spacing: 10) {
                StatChip(value: "\(econ.survivors)", label: "Survivors", color: GR.normal)
                StatChip(value: "\(prot.score)%", label: "Protection", color: prot.status.color)
                StatChip(value: "\(b.cost.released)", label: "Released", color: GR.forest)
            }

            // stage picker
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(title: "Status & Stage", icon: "arrow.triangle.branch")
                    ChipPicker(label: "Stage", options: Stage.allCases, selection: batch.stage) { $0.rawValue }
                    ChipPicker(label: "Priority", options: Priority.allCases, selection: batch.priority) { $0.rawValue }
                    IntField(label: "Released", value: batch.cost.released)
                    ThemedTextEditor(label: "Notes", text: batch.notes)
                }
            }

            // quick nav
            Card {
                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader(title: "Open sections", icon: "square.grid.2x2")
                    NavigationLink(destination: DensityWelfareView()) { detailLink("Density & Welfare", "person.3.fill") }
                    NavigationLink(destination: PredatorNettingView()) { detailLink("Predator & Netting", "shield.fill") }
                    NavigationLink(destination: FeedPhasesView()) { detailLink("Feed Phases", "leaf.fill") }
                    NavigationLink(destination: ReleasePenSoftReleaseView()) { detailLink("Release & Soft Release", "tree.fill") }
                }
            }

            VStack(spacing: 10) {
                PrimaryButton(title: "Update Batch", icon: "checkmark.circle.fill") {
                    store.update(batch.wrappedValue)
                    store.log(.batchUpdated, "Updated “\(batch.wrappedValue.title)”")
                    toastMsg = "Batch updated"
                }
                HStack(spacing: 10) {
                    SecondaryButton(title: "Duplicate Batch") {
                        store.duplicate(batch.wrappedValue); toastMsg = "Duplicated"
                    }
                    NavigationLink(destination: PenPhotoMarkupView()) {
                        Text("Open Markup").font(.gr(15, .semibold)).foregroundColor(GR.primaryActive)
                            .frame(maxWidth: .infinity).padding(.vertical, 13)
                            .background(GR.bgSecondary).cornerRadius(13)
                            .overlay(RoundedRectangle(cornerRadius: 13).stroke(GR.border, lineWidth: 1))
                    }
                }
                NavigationLink(destination: ReportsExportView()) {
                    Text("Open Reports").font(.gr(15, .semibold)).foregroundColor(GR.onWood)
                        .frame(maxWidth: .infinity).padding(.vertical, 13).background(GR.forestGradient).cornerRadius(13)
                }
                DangerButton(title: "Delete Batch", icon: "trash") {
                    store.delete(batch.wrappedValue)
                    toastMsg = "Deleted"
                }
            }
        }
        .toast($toastMsg)
        .onAppear { store.selectedBatchId = batchId }
    }

    private func detailLink(_ title: String, _ icon: String) -> some View {
        HStack {
            Image(systemName: icon).foregroundColor(GR.primary).frame(width: 24)
            Text(title).font(.grBody).foregroundColor(GR.textPrimary)
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundColor(GR.textDisabled)
        }
        .padding(.vertical, 8)
    }
}
