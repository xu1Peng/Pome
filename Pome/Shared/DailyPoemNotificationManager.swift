import Foundation
import UserNotifications

final class DailyPoemNotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = DailyPoemNotificationManager()

    private let center = UNUserNotificationCenter.current()
    private let enabledKey = "pome.notifications.dailyPoemEnabled"
    private let notificationID = "pome.daily-learning-poem"
    private let poemIDKey = "pome.notifications.pendingPoemID"

    var isEnabled: Bool {
        UserDefaults.standard.bool(forKey: enabledKey)
    }

    func authorizationStatus(completion: @escaping (UNAuthorizationStatus) -> Void) {
        center.getNotificationSettings { settings in
            completion(settings.authorizationStatus)
        }
    }

    private override init() {
        super.init()
        center.delegate = self
    }

    func setEnabled(_ enabled: Bool, completion: @escaping (Bool) -> Void) {
        guard enabled else {
            UserDefaults.standard.set(false, forKey: enabledKey)
            center.removePendingNotificationRequests(withIdentifiers: [notificationID])
            completion(false)
            return
        }

        center.getNotificationSettings { [weak self] settings in
            guard let self else { completion(false); return }
            let requestPermission: (@escaping (Bool) -> Void) -> Void = { callback in
                self.center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in callback(granted) }
            }

            let finish: (Bool) -> Void = { granted in
                guard granted else {
                    UserDefaults.standard.set(false, forKey: self.enabledKey)
                    completion(false)
                    return
                }
                UserDefaults.standard.set(true, forKey: self.enabledKey)
                self.scheduleDailyNotification()
                completion(true)
            }

            switch settings.authorizationStatus {
            case .notDetermined:
                requestPermission(finish)
            case .authorized, .provisional, .ephemeral:
                finish(true)
            case .denied:
                finish(false)
            @unknown default:
                finish(false)
            }
        }
    }

    func refreshSchedule() {
        guard isEnabled else { return }
        scheduleDailyNotification()
    }

    func handleNotificationResponse(_ response: UNNotificationResponse, completion: @escaping () -> Void) {
        let poemID = response.notification.request.content.userInfo["poemID"] as? String
            ?? UserDefaults.standard.string(forKey: poemIDKey)
        completion()
        guard let poemID else { return }
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .openPoemFromDailyNotification, object: poemID)
        }
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .list])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        handleNotificationResponse(response, completion: completionHandler)
    }

    private func scheduleDailyNotification() {
        let poems = LearningPoemCatalog.poems(for: .middle) + LearningPoemCatalog.poems(for: .high)
        guard !poems.isEmpty else { return }

        let day = Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 1
        let poem = poems[(day - 1) % poems.count]
        UserDefaults.standard.set(poem.id, forKey: poemIDKey)

        let content = UNMutableNotificationContent()
        content.title = "每日古文"
        content.body = "今天读一篇《\(poem.title)》· \(poem.writer)"
        content.sound = .default
        content.userInfo = ["poemID": poem.id]

        var date = DateComponents()
        date.hour = 9
        date.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: true)
        let request = UNNotificationRequest(identifier: notificationID, content: content, trigger: trigger)
        center.add(request)
    }
}

extension Notification.Name {
    static let openPoemFromDailyNotification = Notification.Name("pome.openPoemFromDailyNotification")
}
