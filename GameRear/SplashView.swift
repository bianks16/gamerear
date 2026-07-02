//
//  SplashView.swift
//  GameRear
//
//  Thematic splash: poults move brooder → rearing pen → forest release pen,
//  the area per bird visibly expanding. 3 simultaneous animated layers.
//

import SwiftUI

struct SplashView: View {
    let onFinished: () -> Void

    // animation state
    @State private var isVisible = true
    @State private var bgShift = false          // layer 1: background gradient
    @State private var penProgress: CGFloat = 0 // layer 2: bird migration across zones
    @State private var pulse = false            // layer 2: pen glow
    @State private var logoIn = false           // layer 3: logo entrance
    @State private var logoScale: CGFloat = 0.6
    @State private var exiting = false

    private let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()
    @State private var elapsed = 0.0

    var body: some View {
        ZStack {
            // Layer 1 — shifting warm background
            LinearGradient(
                colors: [GR.bg, bgShift ? GR.bgSecondary : GR.bgDepth, GR.bg],
                startPoint: bgShift ? .topLeading : .bottomTrailing,
                endPoint: bgShift ? .bottomTrailing : .topLeading
            )
            .ignoresSafeArea()

            // Layer 2 — three pens with expanding area + migrating birds
            VStack(spacing: 34) {
                Spacer()
                penRow
                Spacer()
                // Layer 3 — logo + title
                VStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(GR.amberGradient)
                            .frame(width: 96, height: 96)
                            .shadow(color: GR.amberGlow, radius: pulse ? 26 : 12)
                        Image(systemName: "bird.fill")
                            .font(.system(size: 46, weight: .bold))
                            .foregroundColor(GR.onPrimary)
                    }
                    .scaleEffect(logoScale)
                    .opacity(logoIn ? 1 : 0)

                    Text("Game Rear")
                        .font(.gr(34, .bold))
                        .foregroundColor(GR.textPrimary)
                        .opacity(logoIn ? 1 : 0)
                        .offset(y: logoIn ? 0 : 14)

                    Text("Brood, grow, release to the wild.")
                        .font(.gr(14, .medium))
                        .foregroundColor(GR.textSecondary)
                        .opacity(logoIn ? 1 : 0)
                }
                .scaleEffect(exiting ? 1.35 : 1)
                .opacity(exiting ? 0 : 1)
                Spacer()
            }
            .padding(.horizontal, 24)
        }
        .onAppear(perform: start)
        .onDisappear(perform: stop)
        .onReceive(timer) { _ in tick() }
    }

    // MARK: pen row

    private var penRow: some View {
        HStack(alignment: .bottom, spacing: 10) {
            penZone(title: "Brooder", size: 44, color: GR.action, active: penProgress < 0.34, birds: 5)
            connector
            penZone(title: "Rearing", size: 66, color: GR.primary, active: penProgress >= 0.34 && penProgress < 0.67, birds: 3)
            connector
            penZone(title: "Release", size: 92, color: GR.forest, active: penProgress >= 0.67, birds: 2)
        }
    }

    private var connector: some View {
        Image(systemName: "arrow.right")
            .font(.system(size: 16, weight: .bold))
            .foregroundColor(GR.primary.opacity(0.6))
    }

    private func penZone(title: String, size: CGFloat, color: Color, active: Bool, birds: Int) -> some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(color, style: StrokeStyle(lineWidth: 2, dash: [4, 3]))
                    .background(RoundedRectangle(cornerRadius: 12).fill(color.opacity(active ? 0.18 : 0.06)))
                    .frame(width: size, height: size)
                    .shadow(color: active && pulse ? color.opacity(0.5) : .clear, radius: 12)

                // birds inside, denser in small pens
                Image(systemName: "bird.fill")
                    .font(.system(size: max(9, size * 0.16)))
                    .foregroundColor(color)
                    .opacity(active ? 1 : 0.5)
                    .scaleEffect(active && pulse ? 1.12 : 1)
            }
            Text(title).font(.gr(11, .semibold)).foregroundColor(active ? color : GR.textDisabled)
        }
    }

    // MARK: coordinator

    private func start() {
        isVisible = true
        // layer 1: infinite background drift
        withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) { bgShift = true }
        // layer 2: infinite pen migration + pulse
        withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) { penProgress = 1 }
        withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) { pulse = true }
    }

    private func tick() {
        guard isVisible else { return }
        elapsed += 0.1
        // phase 3 (1.4s): logo entrance
        if elapsed >= 1.4 && !logoIn {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                logoIn = true; logoScale = 1
            }
        }
        // phase 4 (2.5s): designed exit
        if elapsed >= 2.5 && !exiting {
            withAnimation(.easeIn(duration: 0.5)) { exiting = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { onFinished() }
        }
    }

    private func stop() {
        isVisible = false
        timer.upstream.connect().cancel()
        // reset loop state to prevent leaks
        bgShift = false; penProgress = 0; pulse = false
    }
}
