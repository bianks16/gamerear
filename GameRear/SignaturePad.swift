//
//  SignaturePad.swift
//  GameRear
//
//  Finger-drawn signature captured to PNG Data for season sign-off.
//

import SwiftUI

struct SignaturePad: View {
    @Binding var signatureData: Data?
    @State private var lines: [[CGPoint]] = []
    @State private var current: [CGPoint] = []

    var body: some View {
        VStack(spacing: Space.s) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white)
                RoundedRectangle(cornerRadius: 14)
                    .stroke(GR.border, lineWidth: 1)

                SignatureShape(lines: lines + [current])
                    .stroke(GR.textPrimary, style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
                    .padding(6)

                if lines.isEmpty && current.isEmpty {
                    Text("Sign here with your finger")
                        .font(.grCaption)
                        .foregroundColor(GR.textDisabled)
                }
            }
            .frame(height: 180)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in current.append(value.location) }
                    .onEnded { _ in
                        if !current.isEmpty { lines.append(current); current = [] }
                        renderSignature()
                    }
            )

            HStack {
                Button(action: clear) {
                    Label("Clear", systemImage: "trash")
                        .font(.grCaption)
                        .foregroundColor(GR.danger)
                }
                Spacer()
                if signatureData != nil {
                    Label("Captured", systemImage: "checkmark.circle.fill")
                        .font(.grCaption)
                        .foregroundColor(GR.normal)
                }
            }
        }
    }

    private func clear() {
        lines = []; current = []; signatureData = nil
    }

    private func renderSignature() {
        let size = CGSize(width: 600, height: 260)
        let renderer = UIGraphicsImageRenderer(size: size)
        let allLines = lines
        let img = renderer.image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            UIColor(GR.textPrimary).setStroke()
            let path = UIBezierPath()
            path.lineWidth = 3
            path.lineCapStyle = .round
            path.lineJoinStyle = .round
            for line in allLines {
                guard let first = line.first else { continue }
                path.move(to: first)
                for p in line.dropFirst() { path.addLine(to: p) }
            }
            path.stroke()
        }
        signatureData = img.pngData()
    }
}

struct SignatureShape: Shape {
    let lines: [[CGPoint]]
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for line in lines {
            guard let first = line.first else { continue }
            path.move(to: first)
            for p in line.dropFirst() { path.addLine(to: p) }
        }
        return path
    }
}
