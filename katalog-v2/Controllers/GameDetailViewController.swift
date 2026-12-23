import UIKit

final class GameDetailViewController: UIViewController {
    private let gameID: Int
    private let initialTitle: String
    private let previewImageURL: String?
    private let initialGame: Game?
    private let favoriteStore: FavoriteStoring

    private var loadedDetail: GameDetail?
    private var isFavorite = false

    private let scrollView: UIScrollView = {
        let detailScrollView = UIScrollView()
        detailScrollView.translatesAutoresizingMaskIntoConstraints = false
        return detailScrollView
    }()

    private let contentStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private let heroImageView: RemoteImageView = {
        let heroRemoteImageView = RemoteImageView()
        heroRemoteImageView.layer.cornerRadius = 14
        heroRemoteImageView.translatesAutoresizingMaskIntoConstraints = false
        return heroRemoteImageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .title2)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .label
        label.numberOfLines = 0
        return label
    }()

    private let ratingSummaryLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .systemOrange
        label.numberOfLines = 0
        return label
    }()

    private let loadingContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemGroupedBackground
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()

    private let loadingTextLabel: UILabel = {
        let label = UILabel()
        label.text = "Sedang memuat detail item..."
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let detailShimmerBlock1 = ShimmerView()
    private let detailShimmerBlock2 = ShimmerView()
    private let detailShimmerBlock3 = ShimmerView()

    private let infoCardView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemGroupedBackground
        view.layer.cornerRadius = 12
        view.isHidden = true
        return view
    }()

    private let infoStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private let descriptionTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Deskripsi"
        label.font = .preferredFont(forTextStyle: .headline)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .label
        label.isHidden = true
        return label
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .body)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        label.isHidden = true
        return label
    }()

    private let errorStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .center
        stack.isHidden = true
        return stack
    }()

    private let errorLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private lazy var retryButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Coba Lagi"
        let button = UIButton(configuration: config)
        button.addTarget(self, action: #selector(didTapRetry), for: .touchUpInside)
        return button
    }()

    private lazy var favoriteBarButtonItem: UIBarButtonItem = {
        let item = UIBarButtonItem(
            image: UIImage(systemName: "heart"),
            style: .plain,
            target: self,
            action: #selector(didTapFavorite)
        )
        return item
    }()

    init(
        gameID: Int,
        initialTitle: String,
        previewImageURL: String?,
        initialGame: Game? = nil,
        favoriteStore: FavoriteStoring = FavoriteStore.shared
    ) {
        self.gameID = gameID
        self.initialTitle = initialTitle
        self.previewImageURL = previewImageURL
        self.initialGame = initialGame
        self.favoriteStore = favoriteStore
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        checkFavoriteStatus()
        fetchDetail()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        checkFavoriteStatus()
    }

    @objc private func didTapFavorite() {
        if isFavorite {
            favoriteStore.removeFavorite(gameID: gameID)
            isFavorite = false
        } else {
            let gameToSave: Game?
            if let detail = loadedDetail {
                gameToSave = Game(detail: detail)
            } else {
                gameToSave = initialGame
            }
            guard let gameToSave else { return }
            favoriteStore.addFavorite(gameToSave)
            isFavorite = true
        }

        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        updateFavoriteButtonAppearance()
    }

    @objc private func didTapRetry() {
        fetchDetail()
    }
}

private extension GameDetailViewController {
    func setupUI() {
        view.backgroundColor = .systemGroupedBackground
        navigationItem.largeTitleDisplayMode = .never
        navigationItem.rightBarButtonItem = favoriteBarButtonItem
        title = initialTitle
        titleLabel.text = initialTitle

        heroImageView.setImage(urlString: previewImageURL, loadingText: "Memuat gambar sampul...")

        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)

        setupLoadingCard()
        infoCardView.addSubview(infoStack)

        errorStack.addArrangedSubview(errorLabel)
        errorStack.addArrangedSubview(retryButton)

        contentStack.addArrangedSubview(heroImageView)
        contentStack.addArrangedSubview(titleLabel)
        contentStack.addArrangedSubview(ratingSummaryLabel)
        contentStack.addArrangedSubview(loadingContainerView)
        contentStack.addArrangedSubview(errorStack)
        contentStack.addArrangedSubview(infoCardView)
        contentStack.addArrangedSubview(descriptionTitleLabel)
        contentStack.addArrangedSubview(descriptionLabel)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 16),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -16),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24),

            heroImageView.heightAnchor.constraint(equalToConstant: 220),

            infoStack.topAnchor.constraint(equalTo: infoCardView.topAnchor, constant: 14),
            infoStack.leadingAnchor.constraint(equalTo: infoCardView.leadingAnchor, constant: 14),
            infoStack.trailingAnchor.constraint(equalTo: infoCardView.trailingAnchor, constant: -14),
            infoStack.bottomAnchor.constraint(equalTo: infoCardView.bottomAnchor, constant: -14)
        ])
    }

    func setupLoadingCard() {
        [detailShimmerBlock1, detailShimmerBlock2, detailShimmerBlock3].forEach {
            $0.layer.cornerRadius = 8
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        let headerStack = UIStackView(arrangedSubviews: [loadingIndicator, loadingTextLabel])
        headerStack.axis = .horizontal
        headerStack.spacing = 8
        headerStack.alignment = .center
        headerStack.translatesAutoresizingMaskIntoConstraints = false

        let containerStack = UIStackView(arrangedSubviews: [
            headerStack,
            detailShimmerBlock1,
            detailShimmerBlock2,
            detailShimmerBlock3
        ])
        containerStack.axis = .vertical
        containerStack.spacing = 10
        containerStack.translatesAutoresizingMaskIntoConstraints = false

        loadingContainerView.addSubview(containerStack)

        NSLayoutConstraint.activate([
            containerStack.topAnchor.constraint(equalTo: loadingContainerView.topAnchor, constant: 14),
            containerStack.leadingAnchor.constraint(equalTo: loadingContainerView.leadingAnchor, constant: 14),
            containerStack.trailingAnchor.constraint(equalTo: loadingContainerView.trailingAnchor, constant: -14),
            containerStack.bottomAnchor.constraint(equalTo: loadingContainerView.bottomAnchor, constant: -14),

            detailShimmerBlock1.heightAnchor.constraint(equalToConstant: 18),
            detailShimmerBlock2.heightAnchor.constraint(equalToConstant: 18),
            detailShimmerBlock3.heightAnchor.constraint(equalToConstant: 72)
        ])
    }

    func fetchDetail() {
        setLoading(true)

        RAWGService.shared.fetchGameDetail(id: gameID) { [weak self] result in
            guard let self else { return }
            self.setLoading(false)

            switch result {
            case .success(let detail):
                self.render(detail: detail)
            case .failure(let error):
                self.errorLabel.text = error.localizedDescription
                self.errorStack.isHidden = false
            }
        }
    }

    func setLoading(_ isLoading: Bool) {
        loadingContainerView.isHidden = !isLoading
        errorStack.isHidden = true
        if isLoading {
            loadingIndicator.startAnimating()
            detailShimmerBlock1.startShimmer()
            detailShimmerBlock2.startShimmer()
            detailShimmerBlock3.startShimmer()
            infoCardView.isHidden = true
            descriptionTitleLabel.isHidden = true
            descriptionLabel.isHidden = true
        } else {
            loadingIndicator.stopAnimating()
            detailShimmerBlock1.stopShimmer()
            detailShimmerBlock2.stopShimmer()
            detailShimmerBlock3.stopShimmer()
        }
    }

    func checkFavoriteStatus() {
        isFavorite = favoriteStore.isFavorite(gameID: gameID)
        updateFavoriteButtonAppearance()
    }

    func updateFavoriteButtonAppearance() {
        let iconName = isFavorite ? "heart.fill" : "heart"
        favoriteBarButtonItem.image = UIImage(systemName: iconName)
        favoriteBarButtonItem.tintColor = isFavorite ? .systemRed : .label
        favoriteBarButtonItem.accessibilityLabel = isFavorite
            ? "Hapus dari Favorit"
            : "Tambah ke Favorit"
        favoriteBarButtonItem.isEnabled = (loadedDetail != nil || initialGame != nil)
    }
}

private extension GameDetailViewController {
    func render(detail: GameDetail) {
        loadedDetail = detail
        updateFavoriteButtonAppearance()
        title = detail.name
        titleLabel.text = detail.name

        if let imageURL = detail.backgroundImage, imageURL != previewImageURL {
            heroImageView.setImage(urlString: imageURL, loadingText: "Memuat gambar sampul...")
        }

        var ratingText = String(format: "★ %.2f / 5.0", detail.rating)
        if let count = detail.ratingsCount {
            ratingText += " (\(count) ulasan)"
        }
        if let metacritic = detail.metacritic {
            ratingText += "  •  Metacritic: \(metacritic)"
        }
        ratingSummaryLabel.text = ratingText

        infoStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        let genres = detail.genres?.map(\.name).joined(separator: ", ")
        let platforms = detail.platforms?.map(\.platform.name).joined(separator: ", ")
        let developers = detail.developers?.map(\.name).joined(separator: ", ")
        let publishers = detail.publishers?.map(\.name).joined(separator: ", ")

        addInfoRow(title: "Tanggal Rilis", value: DateFormatterHelper.formatReleaseDate(detail.released))
        if let playtime = detail.playtime, playtime > 0 {
            addInfoRow(title: "Estimasi Bermain", value: "\(playtime) jam")
        }
        if let genres, !genres.isEmpty {
            addInfoRow(title: "Genre", value: genres)
        }
        if let platforms, !platforms.isEmpty {
            addInfoRow(title: "Platform", value: platforms)
        }
        if let developers, !developers.isEmpty {
            addInfoRow(title: "Developer", value: developers)
        }
        if let publishers, !publishers.isEmpty {
            addInfoRow(title: "Publisher", value: publishers)
        }
        if let website = detail.website, !website.isEmpty {
            addInfoRow(title: "Website", value: website)
        }

        infoCardView.isHidden = false
        descriptionTitleLabel.isHidden = false

        let rawDescription = detail.descriptionRaw?.trimmingCharacters(in: .whitespacesAndNewlines)
        descriptionLabel.text = (rawDescription?.isEmpty == false)
            ? rawDescription
            : "Deskripsi tidak tersedia untuk item ini."
        descriptionLabel.isHidden = false
    }

    func addInfoRow(title: String, value: String) {
        let infoTitleLabel = UILabel()
        infoTitleLabel.text = title
        infoTitleLabel.font = .preferredFont(forTextStyle: .footnote)
        infoTitleLabel.adjustsFontForContentSizeCategory = true
        infoTitleLabel.textColor = .secondaryLabel

        let infoValueLabel = UILabel()
        infoValueLabel.text = value
        infoValueLabel.font = .preferredFont(forTextStyle: .subheadline)
        infoValueLabel.adjustsFontForContentSizeCategory = true
        infoValueLabel.textColor = .label
        infoValueLabel.numberOfLines = 0

        let row = UIStackView(arrangedSubviews: [infoTitleLabel, infoValueLabel])
        row.axis = .vertical
        row.spacing = 2
        infoStack.addArrangedSubview(row)
    }
}
