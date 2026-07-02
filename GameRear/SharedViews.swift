//
//  SharedViews.swift
//  GameRear
//
//  Common building blocks used across functional screens.
//

import SwiftUI

// MARK: - Empty batch prompt

struct EmptyBatchPrompt: View {
    var message: String = "No batch yet. Create one to begin."
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "bird")
                .font(.system(size: 46)).foregroundColor(GR.primary.opacity(0.6))
            Text(message).font(.grBody).foregroundColor(GR.textSecondary)
                .multilineTextAlignment(.center)
            NavigationLink(destination: BatchSetupView()) {
                Text("＋ New Batch").font(.gr(15, .semibold))
                    .foregroundColor(GR.onPrimary)
                    .padding(.horizontal, 22).padding(.vertical, 12)
                    .background(GR.amberGradient).cornerRadius(12)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(30)
    }
}

// MARK: - Active batch selector bar

struct BatchBar: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        if store.batches.count > 1 {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(store.batches) { b in
                        let active = b.id == (store.activeBatch?.id)
                        Button(action: { store.selectedBatchId = b.id }) {
                            Text(b.title)
                                .font(.gr(13, .semibold))
                                .foregroundColor(active ? GR.onPrimary : GR.textSecondary)
                                .padding(.horizontal, 12).padding(.vertical, 7)
                                .background(active ? AnyView(GR.amberGradient) : AnyView(GR.card))
                                .cornerRadius(18)
                                .overlay(RoundedRectangle(cornerRadius: 18).stroke(active ? Color.clear : GR.border, lineWidth: 1))
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }
}

// MARK: - Screen scaffold (title + scrollable content + background)

struct ScreenScaffold<Content: View>: View {
    let title: String
    var subtitle: String? = nil
    let content: Content
    init(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title; self.subtitle = subtitle; self.content = content()
    }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.m) {
                if let subtitle = subtitle {
                    Text(subtitle).font(.grBody).foregroundColor(GR.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                content
                Color.clear.frame(height: 20)
            }
            .padding(20)
        }
        .background(GR.bg.ignoresSafeArea())
        .navigationBarTitle(title, displayMode: .inline)
    }
}

// MARK: - Batch screen gate (resolves active batch binding or shows empty state)

struct BatchScreen<Content: View>: View {
    @EnvironmentObject var store: AppStore
    let title: String
    var subtitle: String? = nil
    let content: (Binding<Batch>) -> Content

    init(_ title: String, subtitle: String? = nil,
         @ViewBuilder content: @escaping (Binding<Batch>) -> Content) {
        self.title = title; self.subtitle = subtitle; self.content = content
    }

    var body: some View {
        Group {
            if let binding = store.activeBinding() {
                ScreenScaffold(title, subtitle: subtitle) { content(binding) }
            } else {
                ScreenScaffold(title) { EmptyBatchPrompt() }
            }
        }
    }
}

// MARK: - Standard action button block (Save / Keep / Clear + Open next)

struct SaveRow<OpenDest: View>: View {
    let saveTitle: String
    let saveIcon: String
    let keepTitle: String
    let openTitle: String
    let openDest: OpenDest
    let onSave: () -> Void
    let onKeep: () -> Void
    let onClear: () -> Void

    init(saveTitle: String, saveIcon: String = "checkmark.circle.fill",
         keepTitle: String, openTitle: String,
         @ViewBuilder openDest: () -> OpenDest,
         onSave: @escaping () -> Void, onKeep: @escaping () -> Void, onClear: @escaping () -> Void) {
        self.saveTitle = saveTitle; self.saveIcon = saveIcon
        self.keepTitle = keepTitle; self.openTitle = openTitle
        self.openDest = openDest()
        self.onSave = onSave; self.onKeep = onKeep; self.onClear = onClear
    }

    var body: some View {
        VStack(spacing: 10) {
            PrimaryButton(title: saveTitle, icon: saveIcon) { onSave() }
            HStack(spacing: 10) {
                SecondaryButton(title: keepTitle) { onKeep() }
                SecondaryButton(title: "Clear Fields") { onClear() }
            }
            NavigationLink(destination: openDest) {
                HStack(spacing: 6) {
                    Text(openTitle).font(.gr(15, .semibold))
                    Image(systemName: "arrow.right")
                }
                .foregroundColor(GR.onWood)
                .frame(maxWidth: .infinity).padding(.vertical, 13)
                .background(GR.forestGradient).cornerRadius(13)
            }
        }
    }
}

// MARK: - Result banner (engine verdict)

struct ResultBanner: View {
    let status: RiskStatus
    let title: String
    let detail: String
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: status.icon).font(.system(size: 22)).foregroundColor(status.color)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.gr(15, .bold)).foregroundColor(status.color)
                Text(detail).font(.gr(13)).foregroundColor(GR.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
        .padding(14)
        .background(status.color.opacity(0.12))
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(status.color.opacity(0.4), lineWidth: 1))
    }
}

// MARK: - Labeled value row

struct InfoRow: View {
    let label: String
    let value: String
    var valueColor: Color = GR.textPrimary
    var body: some View {
        HStack {
            Text(label).font(.grCaption).foregroundColor(GR.textSecondary)
            Spacer()
            Text(value).font(.gr(14, .semibold)).foregroundColor(valueColor)
        }
        .padding(.vertical, 3)
    }
}

// MARK: - Photo strip with add button

struct PhotoStrip: View {
    @Binding var photos: [Data]
    @State private var showPicker = false
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    Button(action: { showPicker = true }) {
                        VStack(spacing: 6) {
                            Image(systemName: "camera.fill").font(.system(size: 20))
                            Text("Add").font(.gr(11, .semibold))
                        }
                        .foregroundColor(GR.primary)
                        .frame(width: 78, height: 78)
                        .background(GR.bgSecondary).cornerRadius(12)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(GR.border, lineWidth: 1))
                    }
                    ForEach(Array(photos.enumerated()), id: \.offset) { pair in
                        if let img = UIImage(data: pair.element) {
                            ZStack(alignment: .topTrailing) {
                                Image(uiImage: img).resizable().scaledToFill()
                                    .frame(width: 78, height: 78).clipped().cornerRadius(12)
                                Button(action: { photos.remove(at: pair.offset) }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.white)
                                        .background(Circle().fill(GR.danger))
                                }
                                .padding(3)
                            }
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showPicker) {
            ImagePicker { img in if let d = img.compressed() { photos.append(d) } }
        }
    }
}
