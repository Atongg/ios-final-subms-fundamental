import UIKit

final class AboutViewController: UIViewController {
    private enum Profile {
        static let name = "Amran"
        static let role = "iOS Developer"
        static let bio = "Belajar Fundamental Aplikasi iOS | Submission Aplikasi Bentuk Katalog"
        static let photoAssetName = "myphoto"
    }

    private let cardView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemGroupedBackground
        view.layer.cornerRadius = 16
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let avatarContainerView: UIView = {
        let containerView = UIView()
        containerView.clipsToBounds = true
        containerView.layer.cornerRadius = 60
        containerView.layer.borderWidth = 3
        containerView.layer.borderColor = UIColor.tintColor.cgColor
        containerView.backgroundColor = .tertiarySystemFill
        containerView.translatesAutoresizingMaskIntoConstraints = false
        return containerView
    }()

    private let avatarImageView: UIImageView = {
        let profileImageView = UIImageView()
        profileImageView.contentMode = .scaleAspectFill
        profileImageView.tintColor = .tintColor
        profileImageView.translatesAutoresizingMaskIntoConstraints = false
        return profileImageView
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.text = Profile.name
        label.font = .preferredFont(forTextStyle: .title2)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .label
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private let roleBadgeContainer: UIStackView = {
        let container = UIStackView()
        container.backgroundColor = UIColor.tintColor.withAlphaComponent(0.12)
        container.layer.cornerRadius = 10
        container.layer.masksToBounds = true
        container.isLayoutMarginsRelativeArrangement = true
        container.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12)
        container.translatesAutoresizingMaskIntoConstraints = false
        return container
    }()

    private let roleBadgeLabel: UILabel = {
        let label = UILabel()
        label.text = Profile.role
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .tintColor
        label.textAlignment = .center
        return label
    }()

    private let bioLabel: UILabel = {
        let label = UILabel()
        label.text = Profile.bio
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    private func setupUI() {
        title = "About"
        navigationController?.navigationBar.prefersLargeTitles = true
        view.backgroundColor = .systemGroupedBackground

        avatarContainerView.addSubview(avatarImageView)
        configureAvatarImage()
        roleBadgeContainer.addArrangedSubview(roleBadgeLabel)

        let stack = UIStackView(arrangedSubviews: [
            avatarContainerView,
            nameLabel,
            roleBadgeContainer,
            bioLabel
        ])
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(cardView)
        cardView.addSubview(stack)

        NSLayoutConstraint.activate([
            cardView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            cardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            cardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            stack.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 28),
            stack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -28),

            avatarContainerView.widthAnchor.constraint(equalToConstant: 120),
            avatarContainerView.heightAnchor.constraint(equalToConstant: 120)
        ])
    }

    private func configureAvatarImage() {
        guard let customPhoto = UIImage(named: Profile.photoAssetName),
              customPhoto.size.width > 0,
              customPhoto.size.height > 0 else {
            avatarImageView.image = UIImage(systemName: "person.crop.circle.fill")
            avatarImageView.contentMode = .scaleAspectFit
            NSLayoutConstraint.activate([
                avatarImageView.topAnchor.constraint(equalTo: avatarContainerView.topAnchor),
                avatarImageView.leadingAnchor.constraint(equalTo: avatarContainerView.leadingAnchor),
                avatarImageView.trailingAnchor.constraint(equalTo: avatarContainerView.trailingAnchor),
                avatarImageView.bottomAnchor.constraint(equalTo: avatarContainerView.bottomAnchor)
            ])
            return
        }

        avatarImageView.image = customPhoto
        let aspectRatio = customPhoto.size.height / customPhoto.size.width

        if aspectRatio >= 1.0 {
            // Foto portrait: rata atas agar bagian kepala tidak terpotong di bingkai lingkaran.
            NSLayoutConstraint.activate([
                avatarImageView.topAnchor.constraint(equalTo: avatarContainerView.topAnchor),
                avatarImageView.leadingAnchor.constraint(equalTo: avatarContainerView.leadingAnchor),
                avatarImageView.trailingAnchor.constraint(equalTo: avatarContainerView.trailingAnchor),
                avatarImageView.heightAnchor.constraint(equalTo: avatarImageView.widthAnchor, multiplier: aspectRatio)
            ])
        } else {
            // Foto landscape: isi penuh tinggi lingkaran dan posisikan di tengah secara horizontal.
            NSLayoutConstraint.activate([
                avatarImageView.topAnchor.constraint(equalTo: avatarContainerView.topAnchor),
                avatarImageView.bottomAnchor.constraint(equalTo: avatarContainerView.bottomAnchor),
                avatarImageView.centerXAnchor.constraint(equalTo: avatarContainerView.centerXAnchor),
                avatarImageView.widthAnchor.constraint(
                    equalTo: avatarImageView.heightAnchor,
                    multiplier: 1.0 / aspectRatio
                )
            ])
        }
    }
}
