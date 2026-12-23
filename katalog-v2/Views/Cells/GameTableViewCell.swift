import UIKit

final class GameTableViewCell: UITableViewCell {
    static let reuseIdentifier = "GameTableViewCell"

    private let cardView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemGroupedBackground
        view.layer.cornerRadius = 12
        view.layer.masksToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let thumbnailView: RemoteImageView = {
        let view = RemoteImageView()
        view.layer.cornerRadius = 10
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .headline)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .label
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let releaseLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .footnote)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let ratingLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .footnote)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .systemOrange
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let metacriticBadgeContainer: UIStackView = {
        let container = UIStackView()
        container.backgroundColor = .systemGreen
        container.layer.cornerRadius = 6
        container.layer.masksToBounds = true
        container.isLayoutMarginsRelativeArrangement = true
        container.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 3, leading: 7, bottom: 3, trailing: 7)
        container.translatesAutoresizingMaskIntoConstraints = false
        return container
    }()

    private let metacriticBadge: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .caption2)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        thumbnailView.cancelLoading()
        updateCardAppearance(isActive: false, animated: false)
    }

    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        updateCardAppearance(isActive: highlighted || isSelected, animated: animated)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        updateCardAppearance(isActive: selected || isHighlighted, animated: animated)
    }

    private func updateCardAppearance(isActive: Bool, animated: Bool) {
        let applyChanges = {
            self.cardView.backgroundColor = isActive
                ? .tertiarySystemGroupedBackground
                : .secondarySystemGroupedBackground
            self.cardView.transform = isActive
                ? CGAffineTransform(scaleX: 0.98, y: 0.98)
                : .identity
        }

        if animated {
            UIView.animate(withDuration: 0.15, delay: 0, options: [.allowUserInteraction, .beginFromCurrentState]) {
                applyChanges()
            }
        } else {
            applyChanges()
        }
    }

    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none

        contentView.addSubview(cardView)
        cardView.addSubview(thumbnailView)

        metacriticBadgeContainer.addArrangedSubview(metacriticBadge)

        let metaStack = UIStackView(arrangedSubviews: [ratingLabel, metacriticBadgeContainer])
        metaStack.axis = .horizontal
        metaStack.spacing = 8
        metaStack.alignment = .center
        metaStack.translatesAutoresizingMaskIntoConstraints = false

        let textStack = UIStackView(arrangedSubviews: [titleLabel, releaseLabel, metaStack])
        textStack.axis = .vertical
        textStack.spacing = 6
        textStack.alignment = .leading
        textStack.translatesAutoresizingMaskIntoConstraints = false

        cardView.addSubview(textStack)

        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),

            thumbnailView.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 12),
            thumbnailView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            thumbnailView.bottomAnchor.constraint(lessThanOrEqualTo: cardView.bottomAnchor, constant: -12),
            thumbnailView.widthAnchor.constraint(equalToConstant: 96),
            thumbnailView.heightAnchor.constraint(equalToConstant: 96),

            textStack.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 14),
            textStack.leadingAnchor.constraint(equalTo: thumbnailView.trailingAnchor, constant: 12),
            textStack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
            textStack.bottomAnchor.constraint(lessThanOrEqualTo: cardView.bottomAnchor, constant: -14)
        ])
    }

    func configure(with game: Game) {
        titleLabel.text = game.name
        releaseLabel.text = "Rilis: \(DateFormatterHelper.formatReleaseDate(game.released))"
        ratingLabel.text = String(format: "★ %.2f / 5.0", game.rating)

        if let metacritic = game.metacritic {
            metacriticBadgeContainer.isHidden = false
            metacriticBadge.text = "\(metacritic)"
            let badgeColor: UIColor = metacritic >= 75
                ? .systemGreen
                : (metacritic >= 50 ? .systemOrange : .systemRed)
            metacriticBadgeContainer.backgroundColor = badgeColor
        } else {
            metacriticBadgeContainer.isHidden = true
        }

        thumbnailView.setImage(urlString: game.backgroundImage, loadingText: "Memuat...")
    }
}
