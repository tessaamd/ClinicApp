import Foundation

final class Session {
    static let shared = Session()
    private let key = "clinic_current_user_id"

    private init() {}

    var currentUserId: Int? {
        get {
            let v = UserDefaults.standard.integer(forKey: key)
            return v == 0 ? nil : v
        }
        set {
            if let id = newValue {
                UserDefaults.standard.set(id, forKey: key)
            } else {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
    }

    func logout() {
        currentUserId = nil
    }
}
