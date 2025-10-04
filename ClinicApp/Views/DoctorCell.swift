import UIKit

class DoctorCell: UICollectionViewCell {
    static let identifier = "DoctorCell"

    private let imageView = UIImageView()
    private let nameLabel = UILabel()
    private let specLabel = UILabel()
    private let expLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)

        contentView.backgroundColor = .white
        contentView.layer.cornerRadius = 12
        contentView.layer.shadowColor = UIColor.black.cgColor
        contentView.layer.shadowOpacity = 0.1
        contentView.layer.shadowOffset = CGSize(width: 0, height: 2)
        contentView.layer.shadowRadius = 4

        imageView.contentMode = .scaleAspectFill
        imageView.layer.cornerRadius = 8
        imageView.clipsToBounds = true

        nameLabel.font = UIFont.boldSystemFont(ofSize: 16)
        specLabel.font = UIFont.systemFont(ofSize: 14)
        specLabel.textColor = .darkGray
        expLabel.font = UIFont.systemFont(ofSize: 14)
        expLabel.textColor = .gray

        let stack = UIStackView(arrangedSubviews: [nameLabel, specLabel, expLabel])
        stack.axis = .vertical
        stack.spacing = 4

        let mainStack = UIStackView(arrangedSubviews: [imageView, stack])
        mainStack.axis = .horizontal
        mainStack.spacing = 10
        mainStack.alignment = .center

        contentView.addSubview(mainStack)
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        imageView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 60),
            imageView.heightAnchor.constraint(equalToConstant: 60),

            mainStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 10),
            mainStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),
            mainStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            mainStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(with doctor: Doctor) {
        nameLabel.text = doctor.name
        specLabel.text = doctor.spec
        expLabel.text = "Опыт: \(doctor.experience) лет"
        imageView.image = UIImage(named: doctor.imageName) ?? UIImage(systemName: "person.crop.circle.fill")
        imageView.tintColor = .systemGray3
    }
}
