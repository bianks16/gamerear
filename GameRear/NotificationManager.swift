//
//  NotificationManager.swift
//  GameRear
//
//  Real UNUserNotificationCenter reminders for stage moves, feed changes,
//  netting / electric-fence checks and soft release.
//

import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in }
    }

    func authorizationStatus(_ completion: @escaping (UNAuthorizationStatus) -> Void) {
        UNUserNotificationCenter.current().getNotificationSettings { s in
            DispatchQueue.main.async { completion(s.authorizationStatus) }
        }
    }

    func schedule(_ reminder: Reminder) {
        guard reminder.enabled else { return }
        let content = UNMutableNotificationContent()
        content.title = reminder.type.rawValue
        content.body = reminder.batchTitle.isEmpty
            ? "Game Rear reminder"
            : "Batch: \(reminder.batchTitle)"
        content.sound = .default

        let comps: DateComponents
        let repeats: Bool
        switch reminder.repeatRule {
        case .none:
            comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminder.fireDate)
            repeats = false
        case .daily:
            comps = Calendar.current.dateComponents([.hour, .minute], from: reminder.fireDate)
            repeats = true
        case .weekly:
            comps = Calendar.current.dateComponents([.weekday, .hour, .minute], from: reminder.fireDate)
            repeats = true
        }

        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: repeats)
        let request = UNNotificationRequest(identifier: reminder.id.uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
    }

    func cancel(_ reminder: Reminder) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [reminder.id.uuidString])
    }

    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    func pendingCount(_ completion: @escaping (Int) -> Void) {
        UNUserNotificationCenter.current().getPendingNotificationRequests { reqs in
            DispatchQueue.main.async { completion(reqs.count) }
        }
    }
}
