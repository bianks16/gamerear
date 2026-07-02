//
//  OnboardingView.swift
//  GameRear
//
//  4-screen "pen-grow" onboarding. Each screen has a distinct gesture:
//  O1 tap · O2 drag · O3 gyro/tilt parallax · O4 long-press.
//

import SwiftUI
import CoreMotion

struct OnboardingView: View {
    @EnvironmentObject var store: AppStore
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("reminderStyle") private var reminderStyle = "Standard"
    @AppStorage("units") private var units = "metric"

    @State private var page = 0

    // O1
    @State private var species: Species = .pheasant
    @State private var useFrequency: UseFrequency = .seasonal
    @State private var startMode: StartMode = .guided
    // O2
    @State private var poultCount: Double = 200
    @State private var placementDate = Date()
    @State private var source = ""
    @State private var batchSize: BatchSize = .medium
    // O3
    @State private var brooderDensity: DensityLevel = .standard
    @State private var rearingDensity: DensityLevel = .standard
    @State private var releaseDensity: DensityLevel = .low
    // O4
    @State private var batchTitle = "Season Batch A"
    @State private var priority: Priority = .normal
    @State private var photoData: Data? = nil

    var body: some View {
        ZStack {
            GR.bgGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                // top bar: page dots + skip
                HStack {
                    HStack(spacing: 7) {
                        ForEach(0..<4) { i in
                            Capsule()
                                .fill(i == page ? GR.primary : GR.border)
                                .frame(width: i == page ? 22 : 8, height: 8)
                                .animation(.spring(response: 0.4, dampingFraction: 0.7))
                        }
                    }
                    Spacer()
                    Button("Skip") { finish(useSample: false, createBatch: false) }
                        .font(.gr(15, .semibold))
                        .foregroundColor(GR.textSecondary)
                }
                .padding(.horizontal, 22).padding(.top, 14)

                TabView(selection: $page) {
                    O1(species: $species, useFrequency: $useFrequency, startMode: $startMode).tag(0)
                    O2(poultCount: $poultCount, placementDate: $placementDate, source: $source, batchSize: $batchSize).tag(1)
                    O3(species: species, brooder: $brooderDensity, rearing: $rearingDensity,
                       release: $releaseDensity, reminderStyle: $reminderStyle).tag(2)
                    O4(title: $batchTitle, priority: $priority, date: $placementDate,
                       photoData: $photoData, onChoice: handleO4).tag(3)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.easeInOut, value: page)

                // bottom nav
                if page < 3 {
                    HStack(spacing: 12) {
                        if page > 0 {
                            SecondaryButton(title: "Back") {
                                withAnimation { page -= 1 }
                            }
                        }
                        PrimaryButton(title: nextTitle) {
                            withAnimation { page += 1 }
                        }
                    }
                    .padding(.horizontal, 22).padding(.bottom, 18)
                }
            }
        }
        .onAppear { NotificationManager.shared.requestAuthorization() }
    }

    private var nextTitle: String {
        switch page {
        case 0: return "Enter \(species.rawValue)"
        case 1: return "Set Batch"
        case 2: return "Set Stages"
        default: return "Next"
        }
    }

    private func handleO4(_ choice: String) {
        switch choice {
        case "Create Now": finish(useSample: false, createBatch: true)
        case "Use Sample": finish(useSample: true, createBatch: false)
        default: finish(useSample: false, createBatch: false)
        }
    }

    private func finish(useSample: Bool, createBatch: Bool) {
        units = units // persist current
        if useSample {
            store.loadSample()
        } else if createBatch {
            var b = Batch()
            b.title = batchTitle.isEmpty ? "Season Batch" : batchTitle
            b.species = species
            b.poultCount = Int(poultCount)
            b.placementDate = placementDate
            b.source = source
            b.units = units
            b.priority = priority
            b.densityLevel = rearingDensity
            b.welfare.stockingDensity = DensityEngine.recommendedDensity(species: species, stage: .rearing, level: rearingDensity)
            b.rearing.densityPerM2 = b.welfare.stockingDensity
            b.feed.phase = SpeciesPresets.preset(for: species).feedPhases.first?.name ?? "Starter crumb"
            b.feed.protein = SpeciesPresets.preset(for: species).feedPhases.first?.protein ?? 28
            if let photoData = photoData { b.photos = [photoData] }
            store.addBatch(b)
        }
        hasCompletedOnboarding = true
    }
}

// MARK: - O1  (tap-to-select species, bursts particles)

private struct O1: View {
    @Binding var species: Species
    @Binding var useFrequency: UseFrequency
    @Binding var startMode: StartMode
    @State private var burst = false
    @State private var burstFor: Species? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.l) {
                OnboardHeader(icon: "bird.fill",
                              title: "Game Rear Entry",
                              text: "Turn game rearing into a clear stage plan. No account needed.")

                Text("Tap a species").font(.grCaption).foregroundColor(GR.textSecondary)
                HStack(spacing: 12) {
                    ForEach(Species.allCases) { sp in
                        speciesCard(sp)
                    }
                }

                Card {
                    VStack(alignment: .leading, spacing: 14) {
                        ChipPicker(label: "Use Frequency", options: UseFrequency.allCases,
                                   selection: $useFrequency) { $0.rawValue }
                        ChipPicker(label: "Start Mode", options: StartMode.allCases,
                                   selection: $startMode) { $0.rawValue }
                    }
                }

                Card {
                    let preset = SpeciesPresets.preset(for: species)
                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(species.rawValue) plan").font(.grCaption).foregroundColor(GR.textSecondary)
                        Text("Release from ~\(preset.releaseAgeDays) days · brooder \(Int(preset.broodTempStartC))°C start")
                            .font(.grBody).foregroundColor(GR.textPrimary)
                    }
                }
            }
            .padding(22)
        }
    }

    private func speciesCard(_ sp: Species) -> some View {
        let selected = sp == species
        return ZStack {
            VStack(spacing: 8) {
                Image(systemName: sp.icon)
                    .font(.system(size: 30))
                    .foregroundColor(selected ? GR.onPrimary : GR.primary)
                    .scaleEffect(burst && burstFor == sp ? 1.25 : 1)
                Text(sp.rawValue).font(.gr(13, .semibold))
                    .foregroundColor(selected ? GR.onPrimary : GR.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(selected ? AnyView(GR.amberGradient) : AnyView(GR.card))
            .cornerRadius(16)
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(selected ? Color.clear : GR.border, lineWidth: 1))

            // particle burst
            if burst && burstFor == sp {
                ForEach(0..<8) { i in
                    Circle().fill(GR.primaryGlow)
                        .frame(width: 6, height: 6)
                        .offset(x: cos(Double(i) / 8 * 2 * .pi) * 42,
                                y: sin(Double(i) / 8 * 2 * .pi) * 42)
                        .opacity(burst ? 0 : 1)
                }
            }
        }
        .onTapGesture {
            species = sp
            burstFor = sp
            burst = false
            withAnimation(.easeOut(duration: 0.5)) { burst = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) { burst = false }
        }
    }
}

// MARK: - O2  (drag to set poult count)

private struct O2: View {
    @Binding var poultCount: Double
    @Binding var placementDate: Date
    @Binding var source: String
    @Binding var batchSize: BatchSize
    @State private var dragValue: CGFloat = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.l) {
                OnboardHeader(icon: "square.grid.3x3.fill",
                              title: "Batch Setup",
                              text: "Add the batch and placement date. Drag the dial to size the brooder.")

                // drag dial
                Card {
                    VStack(spacing: 14) {
                        Text("\(Int(poultCount))").font(.gr(46, .bold)).foregroundColor(GR.primary)
                        Text("poults").font(.grCaption).foregroundColor(GR.textSecondary)

                        // brooder fill visual
                        GeometryReader { geo in
                            ZStack(alignment: .bottom) {
                                RoundedRectangle(cornerRadius: 12).fill(GR.bgSecondary)
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(GR.amberGradient)
                                    .frame(height: geo.size.height * CGFloat(min(1, poultCount / 800)))
                                HStack(spacing: 3) {
                                    ForEach(0..<min(10, max(1, Int(poultCount / 80))), id: \.self) { _ in
                                        Image(systemName: "bird.fill").font(.system(size: 10)).foregroundColor(GR.onPrimary)
                                    }
                                }
                                .padding(.bottom, 8)
                            }
                        }
                        .frame(height: 90)

                        Text("Drag left / right to adjust")
                            .font(.gr(11, .medium)).foregroundColor(GR.textDisabled)
                    }
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 1)
                            .onChanged { v in
                                let delta = v.translation.width - dragValue
                                dragValue = v.translation.width
                                poultCount = min(800, max(10, poultCount + Double(delta) * 0.8))
                            }
                            .onEnded { _ in dragValue = 0 }
                    )
                }

                ChipPicker(label: "Size preset", options: BatchSize.allCases, selection: $batchSize) { $0.rawValue }
                    .onChange(of: batchSize) { newVal in poultCount = Double(newVal.defaultCount) }

                Card {
                    VStack(alignment: .leading, spacing: 14) {
                        DatePicker("Placement Date", selection: $placementDate, displayedComponents: .date)
                            .font(.grBody).accentColor(GR.primary)
                        FormField(label: "Source", text: $source, placeholder: "Hatchery / supplier")
                    }
                }
            }
            .padding(22)
        }
    }
}

// MARK: - O3  (gyro parallax + live density that reddens when crowded)

private struct O3: View {
    let species: Species
    @Binding var brooder: DensityLevel
    @Binding var rearing: DensityLevel
    @Binding var release: DensityLevel
    @Binding var reminderStyle: String

    @StateObject private var motion = MotionManager()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.l) {
                OnboardHeader(icon: "arrow.up.left.and.arrow.down.right",
                              title: "Stages & Density",
                              text: "Set the stages and stocking density. Tilt your phone — area per bird grows across stages.")

                // parallax pen row
                Card {
                    VStack(spacing: 14) {
                        HStack(alignment: .bottom, spacing: 8) {
                            densityStage("Brooder", .brooder, brooder, offset: motion.roll * 6)
                            densityStage("Rearing", .rearing, rearing, offset: motion.roll * 12)
                            densityStage("Release", .releasePen, release, offset: motion.roll * 20)
                        }
                        Text("Overcrowded stages turn red (peck risk)")
                            .font(.gr(11, .medium)).foregroundColor(GR.textDisabled)
                    }
                }

                Card {
                    VStack(alignment: .leading, spacing: 14) {
                        ChipPicker(label: "Brooder Density", options: DensityLevel.allCases, selection: $brooder) { $0.rawValue }
                        ChipPicker(label: "Rearing Density", options: DensityLevel.allCases, selection: $rearing) { $0.rawValue }
                        ChipPicker(label: "Release Pen", options: DensityLevel.allCases, selection: $release) { $0.rawValue }
                    }
                }

                Card {
                    ChipPicker(label: "Reminder Style", options: ["Gentle", "Standard", "Insistent"], selection: $reminderStyle) { $0 }
                }
            }
            .padding(22)
        }
        .onAppear { motion.start() }
        .onDisappear { motion.stop() }
    }

    private func densityStage(_ title: String, _ stage: Stage, _ level: DensityLevel, offset: Double) -> some View {
        let area = StageEngine.areaPerBird(species: species, stage: stage, level: level)
        // "tight" reddens most; visual size grows with area
        let crowded = level == .tight
        let color: Color = crowded ? GR.danger : (level == .standard ? GR.primary : GR.forest)
        let size: CGFloat = 40 + CGFloat(min(60, area * 60))
        return VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.18))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(color, lineWidth: 2))
                    .frame(width: size, height: size)
                Image(systemName: "bird.fill").foregroundColor(color).font(.system(size: 12))
            }
            .offset(x: CGFloat(offset))
            Text(title).font(.gr(10, .semibold)).foregroundColor(color)
            Text(Fmt.num(area, 2) + "m²").font(.gr(9)).foregroundColor(GR.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - O4  (long-press to create)

private struct O4: View {
    @Binding var title: String
    @Binding var priority: Priority
    @Binding var date: Date
    @Binding var photoData: Data?
    let onChoice: (String) -> Void

    @State private var showPicker = false
    @State private var pressProgress: CGFloat = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.l) {
                OnboardHeader(icon: "checkmark.seal.fill",
                              title: "First Batch Record",
                              text: "Create one batch now or start empty. Long-press the big button to create.")

                Card {
                    VStack(alignment: .leading, spacing: 14) {
                        FormField(label: "Batch Title", text: $title, placeholder: "e.g. Season Batch A")
                        DatePicker("Date", selection: $date, displayedComponents: .date).accentColor(GR.primary)
                        Button(action: { showPicker = true }) {
                            HStack {
                                Image(systemName: photoData == nil ? "photo.badge.plus" : "checkmark.circle.fill")
                                Text(photoData == nil ? "Add Photo" : "Photo added")
                            }
                            .font(.gr(14, .semibold))
                            .foregroundColor(photoData == nil ? GR.primaryActive : GR.normal)
                        }
                        ChipPicker(label: "Priority", options: Priority.allCases, selection: $priority) { $0.rawValue }
                    }
                }

                // long-press create
                ZStack {
                    RoundedRectangle(cornerRadius: 16).fill(GR.amberGradient)
                    RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.25))
                        .scaleEffect(x: pressProgress, y: 1, anchor: .leading)
                    HStack(spacing: 8) {
                        Image(systemName: "hand.tap.fill")
                        Text("Hold to Create Batch Record").font(.gr(16, .bold))
                    }.foregroundColor(GR.onPrimary)
                }
                .frame(height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .gesture(
                    LongPressGesture(minimumDuration: 0.6)
                        .onChanged { _ in withAnimation(.linear(duration: 0.6)) { pressProgress = 1 } }
                        .onEnded { _ in onChoice("Create Now") }
                )
                .simultaneousGesture(
                    DragGesture(minimumDistance: 40).onEnded { _ in withAnimation { pressProgress = 0 } }
                )

                HStack(spacing: 12) {
                    SecondaryButton(title: "Use Sample", icon: "sparkles") { onChoice("Use Sample") }
                    SecondaryButton(title: "Start Empty", icon: "tray") { onChoice("Start Empty") }
                }
            }
            .padding(22)
        }
        .sheet(isPresented: $showPicker) {
            ImagePicker { img in photoData = img.compressed() }
        }
    }
}

// MARK: - Shared header

private struct OnboardHeader: View {
    let icon: String
    let title: String
    let text: String
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                Circle().fill(GR.amberGradient).frame(width: 62, height: 62)
                    .shadow(color: GR.amberGlow, radius: 12)
                Image(systemName: icon).font(.system(size: 28, weight: .bold)).foregroundColor(GR.onPrimary)
            }
            Text(title).font(.gr(26, .bold)).foregroundColor(GR.textPrimary)
            Text(text).font(.grBody).foregroundColor(GR.textSecondary).fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Motion manager for gyro parallax

final class MotionManager: ObservableObject {
    private let manager = CMMotionManager()
    @Published var roll: Double = 0

    func start() {
        guard manager.isDeviceMotionAvailable else { return }
        manager.deviceMotionUpdateInterval = 1 / 30
        manager.startDeviceMotionUpdates(to: .main) { [weak self] data, _ in
            guard let self = self, let data = data else { return }
            self.roll = data.attitude.roll
        }
    }
    func stop() {
        manager.stopDeviceMotionUpdates()
        roll = 0
    }
}
