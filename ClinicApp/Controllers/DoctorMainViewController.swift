import UIKit

class DoctorMainViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    private var doctors: [Doctor] = []
    private var appointments: [Appointment] = []
    private var collectionView: UICollectionView!

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Врачи (врач)"
        view.backgroundColor = .systemBackground

        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Вся статистика", style: .plain, target: self, action: #selector(openStats))

        setupCollectionView()
        loadData()
    }

    private func setupCollectionView() {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: view.frame.width - 32, height: 160)
        layout.sectionInset = UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16)
        layout.minimumLineSpacing = 12

        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.register(DoctorAppointmentsCell.self, forCellWithReuseIdentifier: DoctorAppointmentsCell.identifier)
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.backgroundColor = .clear

        view.addSubview(collectionView)
        collectionView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func loadData() {
        doctors = DatabaseManager.shared.fetchDoctors()
        appointments = DatabaseManager.shared.fetchAppointments()
        collectionView.reloadData()
    }

    @objc private func openStats() {
        let vc = StatsViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    // Collection
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return doctors.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: DoctorAppointmentsCell.identifier, for: indexPath) as? DoctorAppointmentsCell else {
            return UICollectionViewCell()
        }
        let doctor = doctors[indexPath.item]
        let doctorAppointments = appointments.filter { $0.doctorId == doctor.id }
        cell.configure(with: doctor, appointments: doctorAppointments)
        return cell
    }
}
