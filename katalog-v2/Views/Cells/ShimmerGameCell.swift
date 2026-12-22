import UIKit

final class ShimmerGameCell: UITableViewCell {
    static let reuseIdentifier = "ShimmerGameCell"

    private let cardView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemGroupedBackground
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let imageShimmer = ShimmerView()
    private let titleShimmer = ShimmerView()
    private let dateShimmer = ShimmerView()
    private let ratingShimmer = ShimmerView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none

        [imageShimmer, titleShimmer, dateShimmer, ratingShimmer].forEach {
            $0.layer.cornerRadius = 8
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        contentView.addSubview(cardView)
        cardView.addSubview(imageShimmer)
        cardView.addSubview(titleShimmer)
        cardView.addSubview(dateShimmer)
        cardView.addSubview(ratingShimmer)

        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),

            imageShimmer.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 12),
            imageShimmer.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            imageShimmer.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -12),
            imageShimmer.widthAnchor.constraint(equalToConstant: 96),
            imageShimmer.heightAnchor.constraint(equalToConstant: 96),

            titleShimmer.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
            titleShimmer.leadingAnchor.constraint(equalTo: imageShimmer.trailingAnchor, constant: 12),
            titleShimmer.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            titleShimmer.heightAnchor.constraint(equalToConstant: 20),

            dateShimmer.topAnchor.constraint(equalTo: titleShimmer.bottomAnchor, constant: 12),
            dateShimmer.leadingAnchor.constraint(equalTo: titleShimmer.leadingAnchor),
            dateShimmer.widthAnchor.constraint(equalTo: cardView.widthAnchor, multiplier: 0.4),
            dateShimmer.heightAnchor.constraint(equalToConstant: 14),

            ratingShimmer.topAnchor.constraint(equalTo: dateShimmer.bottomAnchor, constant: 12),
            ratingShimmer.leadingAnchor.constraint(equalTo: titleShimmer.leadingAnchor),
            ratingShimmer.widthAnchor.constraint(equalTo: cardView.widthAnchor, multiplier: 0.25),
            ratingShimmer.heightAnchor.constraint(equalToConstant: 14)
        ])
    }

    func startAnimating() {
        imageShimmer.startShimmer()
        titleShimmer.startShimmer()
        dateShimmer.startShimmer()
        ratingShimmer.startShimmer()
    }
}
