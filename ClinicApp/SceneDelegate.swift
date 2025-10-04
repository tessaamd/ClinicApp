import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?


    func deleteOldDatabase() {
        let fileManager = FileManager.default
        let dbName = "clinic.sqlite"
        if let documentDir = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first {
            let dbURL = documentDir.appendingPathComponent(dbName)
            if fileManager.fileExists(atPath: dbURL.path) {
                do {
                    try fileManager.removeItem(at: dbURL)
                    print("✅ Старый файл базы данных удалён: \(dbURL.path)")
                } catch {
                    print("❌ Ошибка при удалении базы данных: \(error)")
                }
            } else {
                print("ℹ️ Файл базы данных не найден — удалять нечего")
            }
        }
    }

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
//        deleteOldDatabase() разкоментить, если надо почистить бд в симуляторе

        guard let windowScene = (scene as? UIWindowScene) else { return }

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = UINavigationController(rootViewController: LoginViewController())
        self.window = window
        window.makeKeyAndVisible()
    }
}
