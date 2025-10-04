import UIKit

class DoctorAppointmentsCell: UICollectionViewCell {
    static let identifier = "DoctorAppointmentsCell"

    private let nameLabel = UILabel()
    private let specLabel = UILabel()
    private let expLabel = UILabel()
    private let appointmentsLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)

        contentView.backgroundColor = .white
        contentView.layer.cornerRadius = 12
        contentView.layer.shadowColor = UIColor.black.cgColor
        contentView.layer.shadowOpacity = 0.1
        contentView.layer.shadowOffset = CGSize(width: 0, height: 2)
        contentView.layer.shadowRadius = 4

        nameLabel.font = .boldSystemFont(ofSize: 16)
        specLabel.font = .systemFont(ofSize: 14)
        specLabel.textColor = .darkGray
        expLabel.font = .systemFont(ofSize: 14)
        expLabel.textColor = .gray

        appointmentsLabel.font = .systemFont(ofSize: 13)
        appointmentsLabel.textColor = .black
        appointmentsLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [nameLabel, specLabel, expLabel, appointmentsLabel])
        stack.axis = .vertical
        stack.spacing = 6

        contentView.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(with doctor: Doctor, appointments: [Appointment]) {
        nameLabel.text = doctor.name
        specLabel.text = doctor.spec
        expLabel.text = "Опыт: \(doctor.experience) лет"

        if appointments.isEmpty {
            appointmentsLabel.text = "Нет записей"
        } else {
            let infos = appointments.map { appt -> String in
                if let user = DatabaseManager.shared.getUserById(appt.userId) {
                    return "\(user.login) — \(appt.timeSlot)"
                } else {
                    return "Пациент #\(appt.userId) — \(appt.timeSlot)"
                }
            }
            appointmentsLabel.text = infos.joined(separator: "\n")
        }
    }
}
