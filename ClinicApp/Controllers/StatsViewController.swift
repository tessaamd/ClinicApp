import UIKit

class StatsViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    private var perDoctor: [(doctorId: Int, doctorName: String, count: Int)] = []
    private var popularSlots: [(timeSlot: String, count: Int)] = []
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Статистика"
        view.backgroundColor = .systemBackground
        setupTable()
        loadStats()
    }

    private func setupTable() {
        view.addSubview(tableView)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func loadStats() {
        perDoctor = DatabaseManager.shared.getAppointmentsCountPerDoctor()
        popularSlots = DatabaseManager.shared.getMostPopularTimeSlots(limit: 10)
        tableView.reloadData()
    }

    func numberOfSections(in tableView: UITableView) -> Int { 3 }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0: return perDoctor.count
        case 1: return popularSlots.count
        case 2: return 1 
        default: return 0
        }
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section {
        case 0: return "Записи по врачам"
        case 1: return "Популярные времена"
        case 2: return "Общее"
        default: return nil
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        switch indexPath.section {
        case 0:
            let item = perDoctor[indexPath.row]
            let cell = UITableViewCell(style: .value1, reuseIdentifier: nil)
            cell.textLabel?.text = item.doctorName
            cell.detailTextLabel?.text = "\(item.count)"
            return cell
        case 1:
            let item = popularSlots[indexPath.row]
            let cell = UITableViewCell(style: .value1, reuseIdentifier: nil)
            cell.textLabel?.text = item.timeSlot
            cell.detailTextLabel?.text = "\(item.count)"
            return cell
        case 2:
            let total = DatabaseManager.shared.getTotalClientsCount()
            let cell = UITableViewCell(style: .value1, reuseIdentifier: nil)
            cell.textLabel?.text = "Клиенты в работе"
            cell.detailTextLabel?.text = "\(total)"
            return cell
        default:
            return UITableViewCell()
        }
    }
}
