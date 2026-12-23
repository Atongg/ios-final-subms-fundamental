import UIKit

final class FavoritesViewController: UIViewController {
    private let favoriteStore: FavoriteStoring
    private var favorites: [Game] = []

    private let tableView: UITableView = {
        let favoritesTableView = UITableView(frame: .zero, style: .plain)
        favoritesTableView.backgroundColor = .systemGroupedBackground
        favoritesTableView.separatorStyle = .none
        favoritesTableView.translatesAutoresizingMaskIntoConstraints = false
        return favoritesTableView
    }()

    private let emptyContainerView: UIView = {
        let view = UIView()
        view.isHidden = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let emptyIconView: UIImageView = {
        let iconView = UIImageView(image: UIImage(systemName: "heart.slash"))
        iconView.contentMode = .scaleAspectFit
        iconView.tintColor = .secondaryLabel
        iconView.translatesAutoresizingMaskIntoConstraints = false
        return iconView
    }()

    private let emptyTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Belum Ada Game Favorit"
        label.font = .preferredFont(forTextStyle: .headline)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .label
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private let emptyMessageLabel: UILabel = {
        let label = UILabel()
        label.text = "Tambahkan game ke daftar favorit melalui halaman detail dengan menekan ikon hati."
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    init(favoriteStore: FavoriteStoring = FavoriteStore.shared) {
        self.favoriteStore = favoriteStore
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigation()
        setupUI()
        observeFavoritesChanges()
        loadFavorites()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadFavorites()
    }

    private func setupNavigation() {
        title = "Favorit"
        navigationController?.navigationBar.prefersLargeTitles = true
    }

    private func setupUI() {
        view.backgroundColor = .systemGroupedBackground

        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(GameTableViewCell.self, forCellReuseIdentifier: GameTableViewCell.reuseIdentifier)
        tableView.contentInset = UIEdgeInsets(top: 8, left: 0, bottom: 16, right: 0)

        let emptyStack = UIStackView(arrangedSubviews: [
            emptyIconView,
            emptyTitleLabel,
            emptyMessageLabel
        ])
        emptyStack.axis = .vertical
        emptyStack.spacing = 10
        emptyStack.alignment = .center
        emptyStack.translatesAutoresizingMaskIntoConstraints = false
        emptyContainerView.addSubview(emptyStack)

        view.addSubview(tableView)
        view.addSubview(emptyContainerView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            emptyContainerView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            emptyContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            emptyContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),

            emptyIconView.widthAnchor.constraint(equalToConstant: 48),
            emptyIconView.heightAnchor.constraint(equalToConstant: 48),

            emptyStack.topAnchor.constraint(equalTo: emptyContainerView.topAnchor),
            emptyStack.leadingAnchor.constraint(equalTo: emptyContainerView.leadingAnchor),
            emptyStack.trailingAnchor.constraint(equalTo: emptyContainerView.trailingAnchor),
            emptyStack.bottomAnchor.constraint(equalTo: emptyContainerView.bottomAnchor)
        ])
    }

    private func observeFavoritesChanges() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleFavoritesDidChange),
            name: .favoritesDidChange,
            object: nil
        )
    }

    @objc private func handleFavoritesDidChange() {
        loadFavorites()
    }

    private func loadFavorites() {
        favorites = favoriteStore.fetchFavorites()
        updateViewState()
    }

    private func updateViewState() {
        let isEmpty = favorites.isEmpty
        tableView.isHidden = isEmpty
        emptyContainerView.isHidden = !isEmpty
        tableView.reloadData()
    }
}

extension FavoritesViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        favorites.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: GameTableViewCell.reuseIdentifier,
            for: indexPath
        ) as? GameTableViewCell else {
            return UITableViewCell()
        }
        cell.configure(with: favorites[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let selectedGame = favorites[indexPath.row]
        let detailVC = GameDetailViewController(
            gameID: selectedGame.id,
            initialTitle: selectedGame.name,
            previewImageURL: selectedGame.backgroundImage,
            initialGame: selectedGame
        )
        navigationController?.pushViewController(detailVC, animated: true)
    }

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        let game = favorites[indexPath.row]
        let deleteAction = UIContextualAction(style: .destructive, title: "Hapus") { [weak self] _, _, completion in
            self?.favoriteStore.removeFavorite(gameID: game.id)
            completion(true)
        }
        deleteAction.image = UIImage(systemName: "trash")
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
}
