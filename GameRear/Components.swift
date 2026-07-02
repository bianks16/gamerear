//
//  Components.swift
//  GameRear
//
//  Reusable, themed UI components (non-generic look).
//

import SwiftUI

// MARK: - Buttons

struct PrimaryButton: View {
    let title: String
    var icon: String? = nil
    var fill: LinearGradient = GR.amberGradient
    var textColor: Color = GR.onPrimary
    let action: () -> Void
    @State private var pressed = false

    var body: some View {
        Button(action: {
            let gen = UIImpactFeedbackGenerator(style: .light); gen.impactOccurred()
            action()
        }) {
            HStack(spacing: 8) {
                if let icon = icon { Image(systemName: icon) }
                Text(title).font(.gr(16, .semibold))
            }
            .foregroundColor(textColor)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(fill)
            .cornerRadius(14)
            .shadow(color: GR.softShadow, radius: 6, x: 0, y: 3)
            .scaleEffect(pressed ? 0.97 : 1)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(DragGesture(minimumDistance: 0)
            .onChanged { _ in withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { pressed = true } }
            .onEnded { _ in withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { pressed = false } })
    }
}

struct ActionButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void
    var body: some View {
        PrimaryButton(title: title, icon: icon, fill: GR.actionGradient, textColor: GR.onAction, action: action)
    }
}

struct WoodButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void
    var body: some View {
        PrimaryButton(title: title, icon: icon, fill: GR.forestGradient, textColor: GR.onWood, action: action)
    }
}

struct DangerButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void
    var body: some View {
        PrimaryButton(title: title, icon: icon,
                      fill: LinearGradient(colors: [GR.danger.opacity(0.9), GR.danger], startPoint: .top, endPoint: .bottom),
                      textColor: GR.onDanger, action: action)
    }
}

struct SecondaryButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon { Image(systemName: icon) }
                Text(title).font(.gr(15, .semibold))
            }
            .foregroundColor(GR.primaryActive)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(GR.bgSecondary)
            .overlay(RoundedRectangle(cornerRadius: 13).stroke(GR.border, lineWidth: 1))
            .cornerRadius(13)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Card

struct Card<Content: View>: View {
    var padding: CGFloat = Space.m
    let content: Content
    init(padding: CGFloat = Space.m, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }
    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(GR.card)
            .cornerRadius(16)
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(GR.border, lineWidth: 1))
            .shadow(color: GR.softShadow, radius: 8, x: 0, y: 4)
    }
}

// MARK: - Section header

struct SectionHeader: View {
    let title: String
    var icon: String? = nil
    var body: some View {
        HStack(spacing: 8) {
            if let icon = icon {
                Image(systemName: icon).foregroundColor(GR.primary)
            }
            Text(title).font(.gr(18, .bold)).foregroundColor(GR.textPrimary)
            Spacer()
        }
    }
}

// MARK: - Stat chip

struct StatChip: View {
    let value: String
    let label: String
    var color: Color = GR.primary
    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(.gr(20, .bold)).foregroundColor(color)
            Text(label).font(.gr(11, .medium)).foregroundColor(GR.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(GR.bgSecondary)
        .cornerRadius(12)
    }
}

// MARK: - Severity badge / status pill

struct StatusPill: View {
    let text: String
    let color: Color
    var icon: String? = nil
    var body: some View {
        HStack(spacing: 5) {
            if let icon = icon { Image(systemName: icon).font(.system(size: 11)) }
            Text(text).font(.gr(12, .semibold))
        }
        .foregroundColor(color)
        .padding(.horizontal, 10).padding(.vertical, 5)
        .background(color.opacity(0.15))
        .cornerRadius(20)
    }
}

// MARK: - Form field

struct FormField: View {
    let label: String
    @Binding var text: String
    var placeholder: String = ""
    var keyboard: UIKeyboardType = .default
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label).font(.grCaption).foregroundColor(GR.textSecondary)
            TextField(placeholder, text: $text)
                .font(.grBody)
                .foregroundColor(GR.textPrimary)
                .keyboardType(keyboard)
                .padding(12)
                .background(GR.bgSecondary)
                .cornerRadius(11)
                .overlay(RoundedRectangle(cornerRadius: 11).stroke(GR.border, lineWidth: 1))
        }
    }
}

struct NumberField: View {
    let label: String
    @Binding var value: Double
    var suffix: String = ""
    @State private var textValue: String = ""
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label).font(.grCaption).foregroundColor(GR.textSecondary)
            HStack {
                TextField("0", text: $textValue)
                    .font(.grBody).foregroundColor(GR.textPrimary)
                    .keyboardType(.decimalPad)
                    .onChange(of: textValue) { newVal in
                        value = Double(newVal.replacingOccurrences(of: ",", with: ".")) ?? 0
                    }
                if !suffix.isEmpty {
                    Text(suffix).font(.grCaption).foregroundColor(GR.textDisabled)
                }
            }
            .padding(12)
            .background(GR.bgSecondary)
            .cornerRadius(11)
            .overlay(RoundedRectangle(cornerRadius: 11).stroke(GR.border, lineWidth: 1))
        }
        .onAppear { textValue = value == 0 ? "" : Fmt.num(value, value.truncatingRemainder(dividingBy: 1) == 0 ? 0 : 1) }
    }
}

struct IntField: View {
    let label: String
    @Binding var value: Int
    @State private var textValue: String = ""
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label).font(.grCaption).foregroundColor(GR.textSecondary)
            TextField("0", text: $textValue)
                .font(.grBody).foregroundColor(GR.textPrimary)
                .keyboardType(.numberPad)
                .onChange(of: textValue) { newVal in value = Int(newVal.filter { $0.isNumber }) ?? 0 }
                .padding(12)
                .background(GR.bgSecondary)
                .cornerRadius(11)
                .overlay(RoundedRectangle(cornerRadius: 11).stroke(GR.border, lineWidth: 1))
        }
        .onAppear { textValue = value == 0 ? "" : "\(value)" }
    }
}

// MARK: - Themed text editor

struct ThemedTextEditor: View {
    let label: String
    @Binding var text: String
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label).font(.grCaption).foregroundColor(GR.textSecondary)
            TextEditor(text: $text)
                .font(.grBody)
                .foregroundColor(GR.textPrimary)
                .frame(minHeight: 84)
                .padding(8)
                .background(GR.bgSecondary)
                .cornerRadius(11)
                .overlay(RoundedRectangle(cornerRadius: 11).stroke(GR.border, lineWidth: 1))
        }
    }
}

// MARK: - Segmented chips (single-select)

struct ChipPicker<T: Hashable>: View {
    let label: String
    let options: [T]
    @Binding var selection: T
    let titleFor: (T) -> String
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if !label.isEmpty { Text(label).font(.grCaption).foregroundColor(GR.textSecondary) }
            FlowChips(items: options, spacing: 8) { opt in
                let selected = opt == selection
                Text(titleFor(opt))
                    .font(.gr(14, .semibold))
                    .foregroundColor(selected ? GR.onPrimary : GR.textSecondary)
                    .padding(.horizontal, 14).padding(.vertical, 9)
                    .background(selected ? AnyView(GR.amberGradient) : AnyView(GR.bgSecondary))
                    .cornerRadius(20)
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(selected ? Color.clear : GR.border, lineWidth: 1))
                    .onTapGesture {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { selection = opt }
                    }
            }
        }
    }
}

// MARK: - Toggle row

struct ToggleRow: View {
    let title: String
    var subtitle: String? = nil
    var icon: String? = nil
    @Binding var isOn: Bool
    var body: some View {
        HStack(spacing: 12) {
            if let icon = icon {
                Image(systemName: icon).foregroundColor(GR.primary).frame(width: 24)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.grBody).foregroundColor(GR.textPrimary)
                if let subtitle = subtitle {
                    Text(subtitle).font(.gr(12)).foregroundColor(GR.textSecondary)
                }
            }
            Spacer()
            Toggle("", isOn: $isOn).labelsHidden()
                .toggleStyle(SwitchToggleStyle(tint: GR.primary))
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Progress ring

struct ProgressRing: View {
    let progress: Double     // 0..1
    var color: Color = GR.primary
    var size: CGFloat = 90
    var lineWidth: CGFloat = 10
    var label: String = ""
    var body: some View {
        ZStack {
            Circle().stroke(GR.bgDepth, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(min(1, max(0, progress))))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 0) {
                Text("\(Int((progress * 100).rounded()))%").font(.gr(size * 0.24, .bold)).foregroundColor(color)
                if !label.isEmpty {
                    Text(label).font(.gr(size * 0.11, .medium)).foregroundColor(GR.textSecondary)
                }
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Density bar (reddens when overcrowded)

struct DensityBar: View {
    let ratio: Double        // actual / recommended (>1 = crowded)
    var body: some View {
        let clamped = min(1.6, max(0, ratio))
        let frac = clamped / 1.6
        let color: Color = ratio <= 1.0 ? GR.normal : (ratio <= 1.25 ? GR.attention : GR.danger)
        return VStack(alignment: .leading, spacing: 4) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(GR.bgDepth)
                    Capsule().fill(color).frame(width: geo.size.width * CGFloat(frac))
                    // recommended marker at ratio 1.0 → 1/1.6 of width
                    Rectangle().fill(GR.textSecondary.opacity(0.5))
                        .frame(width: 2)
                        .position(x: geo.size.width * CGFloat(1.0/1.6), y: geo.size.height / 2)
                }
            }
            .frame(height: 14)
            Text(ratio <= 1.0 ? "Within recommended density"
                 : (ratio <= 1.25 ? "Slightly crowded" : "Overcrowded — peck risk"))
                .font(.gr(11, .medium)).foregroundColor(color)
        }
    }
}

// MARK: - FlowChips (hand-rolled, iOS-14 safe — no Layout API)

struct FlowChips<T: Hashable, Content: View>: View {
    let items: [T]
    var spacing: CGFloat = 8
    let content: (T) -> Content

    init(items: [T], spacing: CGFloat = 8, @ViewBuilder content: @escaping (T) -> Content) {
        self.items = items
        self.spacing = spacing
        self.content = content
    }

    @State private var totalHeight: CGFloat = 0

    var body: some View {
        VStack {
            GeometryReader { geo in
                self.generate(in: geo)
            }
        }
        .frame(height: totalHeight)
    }

    private func generate(in geo: GeometryProxy) -> some View {
        var width = CGFloat.zero
        var height = CGFloat.zero
        let maxWidth = geo.size.width
        return ZStack(alignment: .topLeading) {
            ForEach(Array(items.enumerated()), id: \.offset) { pair in
                content(pair.element)
                    .padding(.trailing, spacing)
                    .padding(.bottom, spacing)
                    .alignmentGuide(.leading) { d in
                        if abs(width - d.width) > maxWidth {
                            width = 0; height -= d.height
                        }
                        let result = width
                        if pair.offset == items.count - 1 { width = 0 } else { width -= d.width }
                        return result
                    }
                    .alignmentGuide(.top) { _ in
                        let result = height
                        if pair.offset == items.count - 1 { height = 0 }
                        return result
                    }
            }
        }
        .background(heightReader($totalHeight))
    }

    private func heightReader(_ binding: Binding<CGFloat>) -> some View {
        GeometryReader { geo -> Color in
            let rect = geo.frame(in: .local)
            DispatchQueue.main.async { binding.wrappedValue = rect.height }
            return Color.clear
        }
    }
}

// MARK: - Confirmation toast

struct Toast: View {
    let message: String
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill").foregroundColor(GR.normal)
            Text(message).font(.gr(14, .semibold)).foregroundColor(GR.textPrimary)
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .background(GR.card)
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(GR.border, lineWidth: 1))
        .shadow(color: GR.softShadow, radius: 10, x: 0, y: 5)
    }
}

// MARK: - Toast modifier

struct ToastModifier: ViewModifier {
    @Binding var message: String?
    func body(content: Content) -> some View {
        ZStack {
            content
            if let message = message {
                VStack {
                    Spacer()
                    Toast(message: message)
                        .padding(.bottom, 30)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                        withAnimation { self.message = nil }
                    }
                }
            }
        }
    }
}

extension View {
    func toast(_ message: Binding<String?>) -> some View {
        modifier(ToastModifier(message: message))
    }

    /// screen background
    func screenBackground() -> some View {
        self.background(GR.bg.ignoresSafeArea())
    }
}
