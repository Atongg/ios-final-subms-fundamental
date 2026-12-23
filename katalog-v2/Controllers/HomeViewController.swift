import UIKit

final class HomeViewController: UIViewController {
    private enum ViewState {
        case loading(message: String)
        case loaded([Game])
        case empty(message: String)
        case error(message: String)
    }

    private var state: ViewState = .loading(message: "Sedang memuat list item...")
    private var games: [Game] = []
    private var searchDebounceWorkItem: DispatchWorkItem?
    private var currentSearchQuery: String = ""

    private let tableView: UITableView = {
        let gamesTableView = UITableView(frame: .zero, style: .plain)
        gamesTableView.backgroundColor = .systemGroupedBackground
        gamesTableView.separatorStyle = .none
        gamesTableView.keyboardDismissMode = .onDrag
        gamesTableView.translatesAutoresizingMaskIntoConstraints = false
        return gamesTableView
    }()

    private let refreshControl = UIRefreshControl()

    private let loadingBannerView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemGroupedBackground
        view.isHidden = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let loadingSpinner: UIActivityIndicatorView = {
        let spinner = UIActivityIndicatorView(style: .medium)
        spinner.translatesAutoresizingMaskIntoConstraints = false
        return spinner
    }()

    private let loadingBannerLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .footnote)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let statusContainerView: UIView = {
        let view = UIView()
        view.isHidden = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let statusIconView: UIImageView = {
        let statusIconImageView = UIImageView()
        statusIconImageView.contentMode = .scaleAspectFit
        statusIconImageView.tintColor = .secondaryLabel
        statusIconImageView.translatesAutoresizingMaskIntoConstraints = false
        return statusIconImageView
    }()

    private let statusMessageLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private lazy var retryButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Coba Lagi"
        config.cornerStyle = .medium
        let button = UIButton(configuration: config)
        button.addTarget(self, action: #selector(didTapRetry), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let searchController: UISearchController = {
        let gameSearchController = UISearchController(searchResultsController: nil)
        gameSearchController.obscuresBackgroundDuringPresentation = false
        gameSearchController.searchBar.placeholder = "Cari Item"
        return gameSearchController
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigation()
        setupUI()
        loadGames(query: nil)
    }

    private func setupNavigation() {
        title = "Beranda"
        navigationController?.navigationBar.prefersLargeTitles = true
        searchController.searchResultsUpdater = self
        searchController.searchBar.delegate = self
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
    }

    private func setupUI() {
        view.backgroundColor = .systemGroupedBackground

        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(GameTableViewCell.self, forCellReuseIdentifier: GameTableViewCell.reuseIdentifier)
        tableView.register(ShimmerGameCell.self, forCellReuseIdentifier: ShimmerGameCell.reuseIdentifier)
        tableView.contentInset = UIEdgeInsets(top: 8, left: 0, bottom: 16, right: 0)

        refreshControl.attributedTitle = NSAttributedString(string: "Memuat ulang list item...")
        refreshControl.addTarget(self, action: #selector(didPullToRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl

        let bannerStack = UIStackView(arrangedSubviews: [loadingSpinner, loadingBannerLabel])
        bannerStack.axis = .horizontal
        bannerStack.spacing = 8
        bannerStack.alignment = .center
        bannerStack.translatesAutoresizingMaskIntoConstraints = false
        loadingBannerView.addSubview(bannerStack)

        let statusStack = UIStackView(arrangedSubviews: [statusIconView, statusMessageLabel, retryButton])
        statusStack.axis = .vertical
        statusStack.spacing = 12
        statusStack.alignment = .center
        statusStack.translatesAutoresizingMaskIntoConstraints = false
        statusContainerView.addSubview(statusStack)

        view.addSubview(loadingBannerView)
        view.addSubview(tableView)
        view.addSubview(statusContainerView)

        NSLayoutConstraint.activate([
            loadingBannerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            loadingBannerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            loadingBannerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            bannerStack.topAnchor.constraint(equalTo: loadingBannerView.topAnchor, constant: 8),
            bannerStack.bottomAnchor.constraint(equalTo: loadingBannerView.bottomAnchor, constant: -8),
            bannerStack.centerXAnchor.constraint(equalTo: loadingBannerView.centerXAnchor),

            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            statusContainerView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            statusContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            statusContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),

            statusIconView.widthAnchor.constraint(equalToConstant: 48),
            statusIconView.heightAnchor.constraint(equalToConstant: 48),

            statusStack.topAnchor.constraint(equalTo: statusContainerView.topAnchor),
            statusStack.leadingAnchor.constraint(equalTo: statusContainerView.leadingAnchor),
            statusStack.trailingAnchor.constraint(equalTo: statusContainerView.trailingAnchor),
            statusStack.bottomAnchor.constraint(equalTo: statusContainerView.bottomAnchor)
        ])

        view.bringSubviewToFront(loadingBannerView)
    }

    private func loadGames(query: String?, showShimmer: Bool = true) {
        let trimmedQuery = query?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        currentSearchQuery = trimmedQuery

        if showShimmer {
            let loadingMessage = trimmedQuery.isEmpty
                ? "Sedang memuat list item..."
                : "Mencari item \"\(trimmedQuery)\"..."
            applyState(.loading(message: loadingMessage))
        }

        RAWGService.shared.fetchGames(
            pageSize: APIConfig.defaultPageSize,
            searchQuery: trimmedQuery.isEmpty ? nil : trimmedQuery
        ) { [weak self] result in
            guard let self, self.currentSearchQuery == trimmedQuery else { return }
            self.refreshControl.endRefreshing()

            switch result {
            case .success(let fetchedGames):
                self.games = fetchedGames
                if fetchedGames.isEmpty {
                    let emptyMessage = trimmedQuery.isEmpty
                        ? "Belum ada data item yang tersedia."
                        : "Tidak ditemukan item dengan kata kunci \"\(trimmedQuery)\"."
                    self.applyState(.empty(message: emptyMessage))
                } else {
                    self.applyState(.loaded(fetchedGames))
                }
            case .failure(let error):
                self.games = []
                self.applyState(.error(message: error.localizedDescription))
            }
        }
    }

    private func applyState(_ newState: ViewState) {
        state = newState

        switch newState {
        case .loading(let message):
            loadingBannerView.isHidden = false
            loadingSpinner.startAnimating()
            loadingBannerLabel.text = message
            statusContainerView.isHidden = true
            tableView.isHidden = false
            tableView.contentInset.top = 38
            tableView.reloadData()

        case .loaded:
            loadingBannerView.isHidden = true
            loadingSpinner.stopAnimating()
            statusContainerView.isHidden = true
            tableView.isHidden = false
            tableView.contentInset.top = 8
            tableView.reloadData()

        case .empty(let message):
            loadingBannerView.isHidden = true
            loadingSpinner.stopAnimating()
            tableView.isHidden = true
            statusContainerView.isHidden = false
            statusIconView.image = UIImage(systemName: "magnifyingglass")
            statusMessageLabel.text = message
            retryButton.isHidden = true

        case .error(let message):
            loadingBannerView.isHidden = true
            loadingSpinner.stopAnimating()
            tableView.isHidden = true
            statusContainerView.isHidden = false
            statusIconView.image = UIImage(systemName: "exclamationmark.triangle")
            statusMessageLabel.text = message
            retryButton.isHidden = false
        }
    }

    @objc private func didPullToRefresh() {
        loadGames(query: currentSearchQuery, showShimmer: games.isEmpty)
    }

    @objc private func didTapRetry() {
        loadGames(query: currentSearchQuery)
    }
}

extension HomeViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch state {
        case .loading:
            return 6
        case .loaded(let items):
            return items.count
        case .empty, .error:
            return 0
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch state {
        case .loading:
            guard let cell = tableView.dequeueReusableCell(
                withIdentifier: ShimmerGameCell.reuseIdentifier,
                for: indexPath
            ) as? ShimmerGameCell else {
                return UITableViewCell()
            }
            cell.startAnimating()
            return cell

        case .loaded(let items):
            guard let cell = tableView.dequeueReusableCell(
                withIdentifier: GameTableViewCell.reuseIdentifier,
                for: indexPath
            ) as? GameTableViewCell else {
                return UITableViewCell()
            }
            cell.configure(with: items[indexPath.row])
            return cell

        case .empty, .error:
            return UITableViewCell()
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard case .loaded(let items) = state else { return }
        let selectedGame = items[indexPath.row]
        let detailVC = GameDetailViewController(
            gameID: selectedGame.id,
            initialTitle: selectedGame.name,
            previewImageURL: selectedGame.backgroundImage,
            initialGame: selectedGame
        )
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

extension HomeViewController: UISearchResultsUpdating, UISearchBarDelegate {
    func updateSearchResults(for searchController: UISearchController) {
        let query = searchController.searchBar.text ?? ""
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)

        searchDebounceWorkItem?.cancel()
        guard trimmed != currentSearchQuery else { return }

        let workItem = DispatchWorkItem { [weak self] in
            self?.loadGames(query: trimmed)
        }
        searchDebounceWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45, execute: workItem)
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchDebounceWorkItem?.cancel()
        loadGames(query: searchBar.text)
    }

    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchDebounceWorkItem?.cancel()
        if !currentSearchQuery.isEmpty {
            loadGames(query: nil)
        }
    }
}
