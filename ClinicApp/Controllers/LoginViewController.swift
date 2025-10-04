import UIKit

class LoginViewController: UIViewController {

    let loginField = UITextField()
    let passwordField = UITextField()
    let loginButton = UIButton(type: .system)
    let registerButton = UIButton(type: .system)
    let logo = UIImageView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        title = "Вход"
        setupUI()
    }

    private func setupUI() {
        logo.image = UIImage(named: "logo")
        logo.contentMode = .scaleAspectFit
        logo.translatesAutoresizingMaskIntoConstraints = false

        loginField.placeholder = "Логин"
        loginField.borderStyle = .roundedRect

        passwordField.placeholder = "Пароль"
        passwordField.isSecureTextEntry = true
        passwordField.borderStyle = .roundedRect

        loginButton.setTitle("Войти", for: .normal)
        loginButton.addTarget(self, action: #selector(handleLogin), for: .touchUpInside)

        registerButton.setTitle("Регистрация", for: .normal)
        registerButton.addTarget(self, action: #selector(openRegistration), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [loginField, passwordField, loginButton, registerButton])
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .fill

        view.addSubview(logo)
        view.addSubview(stack)

        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            logo.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logo.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            logo.heightAnchor.constraint(equalToConstant: 120),
            logo.widthAnchor.constraint(equalToConstant: 120),

            stack.topAnchor.constraint(equalTo: logo.bottomAnchor, constant: 30),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])
    }

    @objc private func handleLogin() {
        guard let login = loginField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !login.isEmpty,
              let password = passwordField.text, !password.isEmpty else {
            showAlert(title: "Ошибка", message: "Введите логин и пароль")
            return
        }

        let (success, user) = DatabaseManager.shared.loginUserModel(login: login, password: password)
        if success, let user = user {
            Session.shared.currentUserId = user.id
            if user.role == "doctor" {
                let doctorVC = DoctorMainViewController()
                if let scene = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate,
                   let window = scene.window {
                    let nav = UINavigationController(rootViewController: doctorVC)
                    window.setRootViewController(nav, animated: true)
                }
            } else {
                let mainVC = MainViewController()
                if let scene = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate,
                   let window = scene.window {
                    let nav = UINavigationController(rootViewController: mainVC)
                    window.setRootViewController(nav, animated: true)
                }
            }
        } else {
            showAlert(title: "Ошибка", message: "Неверный логин или пароль")
        }
    }

    @objc private func openRegistration() {
        let regVC = RegistrationViewController()
        navigationController?.pushViewController(regVC, animated: true)
    }

    private func showAlert(title: String = "Ошибка", message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "ОК", style: .default))
        present(alert, animated: true)
    }
}
