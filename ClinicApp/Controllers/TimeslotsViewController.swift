import UIKit

class TimeslotsViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    private let doctor: Doctor
    private var timeSlots: [String] = [
        "09:00", "10:00", "11:00", "12:00",
        "14:00", "15:00", "16:00", "17:00"
    ]
    private let tableView = UITableView()

    init(doctor: Doctor) {
        self.doctor = doctor
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Запись: \(doctor.name)"
        view.backgroundColor = .systemBackground
        setupTable()
        filterTakenSlots()
    }

    private func setupTable() {
        tableView.delegate = self
        tableView.dataSource = self
        view.addSubview(tableView)
        tableView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func filterTakenSlots() {
        timeSlots = timeSlots.filter { DatabaseManager.shared.isTimeSlotAvailable(doctorId: doctor.id, timeSlot: $0) }
        tableView.reloadData()
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return timeSlots.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
        cell.textLabel?.text = timeSlots[indexPath.row]
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let currentUser = Session.shared.currentUserId else {
            showAlert(title: "Ошибка", message: "Войдите, чтобы записаться")
            return
        }

        let selected = timeSlots[indexPath.row]
        if DatabaseManager.shared.userHasAppointment(userId: currentUser) {
            showAlert(title: "Ошибка", message: "У вас уже есть запись. Нельзя записаться повторно.")
            return
        }

        if !DatabaseManager.shared.isTimeSlotAvailable(doctorId: doctor.id, timeSlot: selected) {
            showAlert(title: "Время занято", message: "Этот таймслот уже занят")
            filterTakenSlots()
            return
        }

        let ok = DatabaseManager.shared.addAppointment(userId: currentUser, doctorId: doctor.id, timeSlot: selected)
        if ok {
            timeSlots.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .automatic)

            let alert = UIAlertController(title: "Готово", message: "Вы записаны на \(selected)", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "ОК", style: .default))
            present(alert, animated: true)
        } else {
            showAlert(title: "Ошибка", message: "Не удалось записаться (возможно параллельно заняли слот)")
            filterTakenSlots()
        }
    }

    private func showAlert(title: String = "Ошибка", message: String) {
        let a = UIAlertController(title: title, message: message, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "ОК", style: .default))
        present(a, animated: true)
    }
}
