import UIKit

class RegistrationViewController: UIViewController {

    let loginField = UITextField()
    let passwordField = UITextField()
    let phoneField = UITextField()
    let omsField = UITextField()
    let registerButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        title = "Регистрация"
        setupUI()
    }

    private func setupUI() {
        loginField.placeholder = "Логин"
        loginField.borderStyle = .roundedRect

        passwordField.placeholder = "Пароль"
        passwordField.isSecureTextEntry = true
        passwordField.borderStyle = .roundedRect

        phoneField.placeholder = "Телефон"
        phoneField.borderStyle = .roundedRect

        omsField.placeholder = "Номер ОМС"
        omsField.borderStyle = .roundedRect

        registerButton.setTitle("Зарегистрироваться", for: .normal)
        registerButton.addTarget(self, action: #selector(handleRegister), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [loginField, passwordField, phoneField, omsField, registerButton])
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .fill

        view.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
    }

    @objc private func handleRegister() {
        guard let login = loginField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !login.isEmpty,
              let password = passwordField.text, !password.isEmpty,
              let phone = phoneField.text, !phone.isEmpty,
              let oms = omsField.text, !oms.isEmpty else {
            showAlert(title: "Ошибка", message: "Заполните все поля")
            return
        }

        if DatabaseManager.shared.getUser(login: login) != nil {
            showAlert(title: "Ошибка", message: "Пользователь с таким логином уже существует")
            return
        }

        let (ok, newId) = DatabaseManager.shared.insertUser(login: login, password: password, role: "client", phone: phone, oms: oms)
        if ok, let id = newId {
            Session.shared.currentUserId = id
            let main = MainViewController()
            if let scene = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate,
               let window = scene.window {
                let nav = UINavigationController(rootViewController: main)
                window.setRootViewController(nav, animated: true)
            }
        } else {
            showAlert(title: "Ошибка", message: "Не удалось зарегистрироваться")
        }
    }

    private func showAlert(title: String = "Ошибка", message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "ОК", style: .default))
        present(alert, animated: true)
    }
}
