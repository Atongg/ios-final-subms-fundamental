import UIKit

final class RemoteImageView: UIView {
    private let imageView: UIImageView = {
        let coverImageView = UIImageView()
        coverImageView.contentMode = .scaleAspectFill
        coverImageView.clipsToBounds = true
        coverImageView.translatesAutoresizingMaskIntoConstraints = false
        return coverImageView
    }()

    private let shimmerView: ShimmerView = {
        let view = ShimmerView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()

    private let statusLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .caption2)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 1
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let placeholderImageView: UIImageView = {
        let placeholderIconView = UIImageView(image: UIImage(systemName: "gamecontroller.fill"))
        placeholderIconView.contentMode = .scaleAspectFit
        placeholderIconView.tintColor = .tertiaryLabel
        placeholderIconView.isHidden = true
        placeholderIconView.translatesAutoresizingMaskIntoConstraints = false
        return placeholderIconView
    }()

    private var currentTask: URLSessionDataTask?
    private var currentURL: URL?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    private func setupView() {
        backgroundColor = .secondarySystemBackground
        clipsToBounds = true

        addSubview(shimmerView)
        addSubview(imageView)
        addSubview(placeholderImageView)
        addSubview(activityIndicator)
        addSubview(statusLabel)

        NSLayoutConstraint.activate([
            shimmerView.topAnchor.constraint(equalTo: topAnchor),
            shimmerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            shimmerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            shimmerView.bottomAnchor.constraint(equalTo: bottomAnchor),

            imageView.topAnchor.constraint(equalTo: topAnchor),
            imageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: bottomAnchor),

            placeholderImageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            placeholderImageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            placeholderImageView.widthAnchor.constraint(equalToConstant: 28),
            placeholderImageView.heightAnchor.constraint(equalToConstant: 28),

            activityIndicator.centerXAnchor.constraint(equalTo: centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -8),

            statusLabel.topAnchor.constraint(equalTo: activityIndicator.bottomAnchor, constant: 4),
            statusLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
            statusLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4)
        ])
    }

    func setImage(urlString: String?, loadingText: String = "Memuat...") {
        cancelLoading()

        guard let urlString, let url = URL(string: urlString) else {
            showPlaceholder()
            return
        }

        currentURL = url
        showLoading(text: loadingText)

        currentTask = ImageLoader.shared.loadImage(from: url) { [weak self] image in
            guard let self, self.currentURL == url else { return }
            if let image {
                self.showImage(image)
            } else {
                self.showPlaceholder()
            }
        }
    }

    func cancelLoading() {
        currentTask?.cancel()
        currentTask = nil
        currentURL = nil
    }

    private func showLoading(text: String) {
        imageView.image = nil
        imageView.isHidden = true
        placeholderImageView.isHidden = true
        shimmerView.startShimmer()
        activityIndicator.startAnimating()
        statusLabel.text = text
        statusLabel.isHidden = false
    }

    private func showImage(_ image: UIImage) {
        shimmerView.stopShimmer()
        activityIndicator.stopAnimating()
        statusLabel.isHidden = true
        placeholderImageView.isHidden = true
        imageView.image = image
        imageView.isHidden = false
    }

    private func showPlaceholder() {
        shimmerView.stopShimmer()
        activityIndicator.stopAnimating()
        statusLabel.isHidden = true
        imageView.image = nil
        imageView.isHidden = true
        placeholderImageView.isHidden = false
    }
}
