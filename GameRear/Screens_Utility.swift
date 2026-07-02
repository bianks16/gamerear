//
//  Screens_Utility.swift
//  GameRear
//
//  13 Material List · 15 Layout Board.
//

import SwiftUI

// MARK: - 13 Material List

struct MaterialListView: View {
    @EnvironmentObject var store: AppStore
    @State private var toastMsg: String? = nil

    var body: some View {
        BatchScreen("Material List", subtitle: "Full game-rearing material list.") { batch in
            let b = batch.wrappedValue
            let grouped = Dictionary(grouping: b.materials, by: { $0.category })
            let categories = ["Pens & Netting", "Fence & Feeders", "Bits", "Habitat"]
            VStack(spacing: Space.m) {
                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        InfoRow(label: "Batch", value: b.title)
                        InfoRow(label: "Items", value: "\(b.materials.count)")
                        InfoRow(label: "Packed", value: "\(b.materials.filter { $0.checked }.count)/\(b.materials.count)",
                                valueColor: GR.normal)
                    }
                }

                if b.materials.isEmpty {
                    Card {
                        VStack(spacing: 10) {
                            Text("No list yet. Build one from the batch scale.")
                                .font(.grBody).foregroundColor(GR.textSecondary)
                        }
                    }
                } else {
                    ForEach(categories, id: \.self) { cat in
                        if let items = grouped[cat], !items.isEmpty {
                            Card {
                                VStack(alignment: .leading, spacing: 8) {
                                    SectionHeader(title: cat, icon: "shippingbox.fill")
                                    ForEach(items) { item in
                                        let idx = b.materials.firstIndex(where: { $0.id == item.id }) ?? 0
                                        Button(action: {
                                            batch.materials[idx].checked.wrappedValue.toggle()
                                        }) {
                                            HStack {
                                                Image(systemName: item.checked ? "checkmark.square.fill" : "square")
                                                    .foregroundColor(item.checked ? GR.normal : GR.textDisabled)
                                                Text(item.name).font(.grBody)
                                                    .foregroundColor(GR.textPrimary)
                                                    .strikethrough(item.checked)
                                                Spacer()
                                                Text(item.qty).font(.gr(12, .semibold)).foregroundColor(GR.primary)
                                            }
                                            .padding(.vertical, 4)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                            }
                        }
                    }
                }

                VStack(spacing: 10) {
                    PrimaryButton(title: "Build List", icon: "hammer.fill") {
                        batch.materials.wrappedValue = MaterialEngine.buildList(b)
                        store.log(.batchUpdated, "Material list built for “\(b.title)”")
                        toastMsg = "List built"
                    }
                    HStack(spacing: 10) {
                        SecondaryButton(title: "Keep List") { toastMsg = "List saved" }
                        SecondaryButton(title: "Clear Fields") { batch.materials.wrappedValue = [] }
                    }
                    NavigationLink(destination: BatchDetailView(batchId: b.id)) {
                        Text("Open Batch Detail").font(.gr(15, .semibold)).foregroundColor(GR.onWood)
                            .frame(maxWidth: .infinity).padding(.vertical, 13).background(GR.forestGradient).cornerRadius(13)
                    }
                }
            }
        }
        .toast($toastMsg)
    }
}

// MARK: - 15 Layout Board

struct LayoutBoardView: View {
    @EnvironmentObject var store: AppStore
    @State private var toastMsg: String? = nil
    @State private var selectedSymbol = "flame.fill"

    private let palette: [(String, String, String)] = [
        ("Brooder", "flame.fill", "#EE8A3A"),
        ("Rearing Pen", "square.grid.2x2.fill", "#D99A36"),
        ("Release Pen", "tree.fill", "#6E7A33"),
        ("Netting", "grid", "#38BDF8"),
        ("Feeder", "leaf.fill", "#5FA84A"),
        ("Water", "drop.fill", "#1FA6C0")
    ]

    var body: some View {
        BatchScreen("Layout Board", subtitle: "See the whole rearing setup in one plan.") { batch in
            let b = batch.wrappedValue
            VStack(spacing: Space.m) {
                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        InfoRow(label: "Batch", value: b.title)
                        Text("Tap the canvas to place the selected item. Drag items to move.")
                            .font(.gr(11)).foregroundColor(GR.textDisabled)
                    }
                }

                // canvas
                GeometryReader { geo in
                    ZStack {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(GR.bgSecondary)
                        // grid
                        Path { path in
                            let step: CGFloat = 30
                            var x: CGFloat = 0
                            while x < geo.size.width { path.move(to: CGPoint(x: x, y: 0)); path.addLine(to: CGPoint(x: x, y: geo.size.height)); x += step }
                            var y: CGFloat = 0
                            while y < geo.size.height { path.move(to: CGPoint(x: 0, y: y)); path.addLine(to: CGPoint(x: geo.size.width, y: y)); y += step }
                        }
                        .stroke(GR.border.opacity(0.5), lineWidth: 0.5)

                        ForEach(b.layout) { item in
                            let idx = b.layout.firstIndex(where: { $0.id == item.id }) ?? 0
                            layoutChip(item)
                                .position(x: geo.size.width * CGFloat(item.xRel),
                                          y: geo.size.height * CGFloat(item.yRel))
                                .gesture(DragGesture().onChanged { v in
                                    batch.layout[idx].xRel.wrappedValue = Double(max(0, min(1, v.location.x / geo.size.width)))
                                    batch.layout[idx].yRel.wrappedValue = Double(max(0, min(1, v.location.y / geo.size.height)))
                                })
                        }
                    }
                    .contentShape(Rectangle())
                    .gesture(DragGesture(minimumDistance: 0).onEnded { v in
                        guard let sel = palette.first(where: { $0.1 == selectedSymbol }) else { return }
                        let item = LayoutItem(label: sel.0, symbol: sel.1,
                                              xRel: Double(max(0, min(1, v.location.x / geo.size.width))),
                                              yRel: Double(max(0, min(1, v.location.y / geo.size.height))),
                                              colorHex: sel.2)
                        batch.layout.wrappedValue.append(item)
                    })
                }
                .frame(height: 320)

                // palette
                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Item").font(.grCaption).foregroundColor(GR.textSecondary)
                        FlowChips(items: palette.map { $0.1 }, spacing: 8) { sym in
                            let sel = palette.first(where: { $0.1 == sym })!
                            let active = sym == selectedSymbol
                            HStack(spacing: 5) {
                                Image(systemName: sym)
                                Text(sel.0).font(.gr(12, .semibold))
                            }
                            .foregroundColor(active ? .white : GR.textSecondary)
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .background(active ? Color(hex: sel.2) : GR.bgSecondary)
                            .cornerRadius(18)
                            .overlay(RoundedRectangle(cornerRadius: 18).stroke(active ? Color.clear : GR.border, lineWidth: 1))
                            .onTapGesture { selectedSymbol = sym }
                        }
                    }
                }

                VStack(spacing: 10) {
                    PrimaryButton(title: "Place Items", icon: "plus.viewfinder") {
                        toastMsg = "Layout has \(b.layout.count) item(s)"
                    }
                    HStack(spacing: 10) {
                        SecondaryButton(title: "Keep Layout") {
                            store.log(.batchUpdated, "Layout saved for “\(b.title)”"); toastMsg = "Layout saved"
                        }
                        SecondaryButton(title: "Clear Fields") { batch.layout.wrappedValue = [] }
                    }
                    NavigationLink(destination: RemindersCenterView()) {
                        Text("Open Reminders").font(.gr(15, .semibold)).foregroundColor(GR.onWood)
                            .frame(maxWidth: .infinity).padding(.vertical, 13).background(GR.forestGradient).cornerRadius(13)
                    }
                }
            }
        }
        .toast($toastMsg)
    }

    private func layoutChip(_ item: LayoutItem) -> some View {
        VStack(spacing: 2) {
            ZStack {
                Circle().fill(Color(hex: item.colorHex)).frame(width: 40, height: 40)
                    .shadow(color: GR.softShadow, radius: 3, x: 0, y: 2)
                Image(systemName: item.symbol).foregroundColor(.white).font(.system(size: 17))
            }
            Text(item.label).font(.gr(9, .semibold)).foregroundColor(GR.textPrimary)
        }
    }
}
