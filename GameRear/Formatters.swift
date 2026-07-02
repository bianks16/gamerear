//
//  Formatters.swift
//  GameRear
//

import Foundation

enum Fmt {
    static let shortDate: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "d MMM yyyy"; return f
    }()
    static let dayMonth: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "d MMM"; return f
    }()
    static let timeOnly: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "HH:mm"; return f
    }()
    static let dateTime: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "d MMM, HH:mm"; return f
    }()

    static func date(_ d: Date?) -> String {
        guard let d = d else { return "—" }
        return shortDate.string(from: d)
    }
    static func dateTimeStr(_ d: Date) -> String { dateTime.string(from: d) }

    static func num(_ v: Double, _ dp: Int = 1) -> String {
        String(format: "%.\(dp)f", v)
    }
    static func pct(_ v: Double) -> String { "\(Int(v.rounded()))%" }

    static func money(_ v: Double, _ symbol: String) -> String {
        symbol + String(format: "%.2f", v)
    }
    static func area(_ m2: Double, metric: Bool) -> String {
        metric ? "\(num(m2, 1)) m²" : "\(num(m2 * 10.764, 1)) ft²"
    }
}
