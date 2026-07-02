//
//  MainTabView.swift
//  GameRear
//
//  Custom 5-tab shell: Birds · Pens · Rearing · Release · Reports.
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var store: AppStore
    @State private var tab = 0

    private let tabs: [(String, String)] = [
        ("Birds", "bird.fill"),
        ("Pens", "square.grid.2x2.fill"),
        ("Rearing", "flame.fill"),
        ("Release", "tree.fill"),
        ("Reports", "doc.text.fill")
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            GR.bg.ignoresSafeArea()

            Group {
                switch tab {
                case 0: BirdsTab()
                case 1: PensTab()
                case 2: RearingTab()
                case 3: ReleaseTab()
                default: ReportsTab()
                }
            }
            .padding(.bottom, 64)

            customTabBar
        }
        .onAppear { NotificationManager.shared.requestAuthorization() }
    }

    private var customTabBar: some View {
        HStack(spacing: 0) {
            ForEach(0..<tabs.count, id: \.self) { i in
                Button(action: {
                    let gen = UISelectionFeedbackGenerator(); gen.selectionChanged()
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { tab = i }
                }) {
                    VStack(spacing: 4) {
                        Image(systemName: tabs[i].1)
                            .font(.system(size: 19, weight: tab == i ? .bold : .regular))
                            .scaleEffect(tab == i ? 1.12 : 1)
                        Text(tabs[i].0).font(.gr(10, .semibold))
                    }
                    .foregroundColor(tab == i ? GR.primaryActive : GR.textDisabled)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 24)
        .background(
            GR.card
                .overlay(Rectangle().fill(GR.border).frame(height: 1), alignment: .top)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}

// MARK: - Reusable hub scaffolding

struct HubToolRow<Destination: View>: View {
    let title: String
    let subtitle: String
    let icon: String
    var tint: Color = GR.primary
    let destination: Destination

    init(title: String, subtitle: String, icon: String, tint: Color = GR.primary,
         @ViewBuilder destination: () -> Destination) {
        self.title = title; self.subtitle = subtitle; self.icon = icon
        self.tint = tint; self.destination = destination()
    }

    var body: some View {
        NavigationLink(destination: destination) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12).fill(tint.opacity(0.15)).frame(width: 46, height: 46)
                    Image(systemName: icon).font(.system(size: 20)).foregroundColor(tint)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.gr(16, .semibold)).foregroundColor(GR.textPrimary)
                    Text(subtitle).font(.gr(12)).foregroundColor(GR.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundColor(GR.textDisabled)
            }
            .padding(14)
            .background(GR.card)
            .cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(GR.border, lineWidth: 1))
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct HubHeader: View {
    let title: String
    let subtitle: String
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.gr(30, .bold)).foregroundColor(GR.textPrimary)
            Text(subtitle).font(.grBody).foregroundColor(GR.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20).padding(.top, 8)
    }
}
