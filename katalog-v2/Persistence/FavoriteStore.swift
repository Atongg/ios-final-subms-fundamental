import CoreData
import Foundation

extension Notification.Name {
    static let favoritesDidChange = Notification.Name("favoritesDidChange")
}

protocol FavoriteStoring {
    func isFavorite(gameID: Int) -> Bool
    func fetchFavorites() -> [Game]
    func addFavorite(_ game: Game)
    func removeFavorite(gameID: Int)
}

final class FavoriteStore: FavoriteStoring {
    static let shared = FavoriteStore()

    private let stack: CoreDataStack
    private let notificationCenter: NotificationCenter

    init(
        stack: CoreDataStack = .shared,
        notificationCenter: NotificationCenter = .default
    ) {
        self.stack = stack
        self.notificationCenter = notificationCenter
    }

    /// Memastikan apakah game dengan ID tertentu sudah tersimpan di daftar favorit.
    func isFavorite(gameID: Int) -> Bool {
        let request = FavoriteGameEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %lld", Int64(gameID))
        request.fetchLimit = 1

        do {
            let count = try stack.viewContext.count(for: request)
            return count > 0
        } catch {
            return false
        }
    }

    /// Mengambil seluruh daftar game favorit, diurutkan dari yang terbaru ditambahkan.
    func fetchFavorites() -> [Game] {
        let request = FavoriteGameEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]

        do {
            let entities = try stack.viewContext.fetch(request)
            return entities.map { $0.toGame() }
        } catch {
            return []
        }
    }

    /// Menambahkan game ke daftar favorit menggunakan `id` game sebagai kunci unik agar tidak duplikat.
    func addFavorite(_ game: Game) {
        let context = stack.viewContext
        let existing = fetchEntity(by: game.id)
        let entity = existing ?? FavoriteGameEntity(context: context)
        let preservedCreatedAt = existing?.createdAt ?? Date()

        entity.update(from: game, createdAt: preservedCreatedAt)
        stack.saveContext()
        notificationCenter.post(name: .favoritesDidChange, object: nil)
    }

    /// Menghapus game dari daftar favorit berdasarkan `id` game.
    func removeFavorite(gameID: Int) {
        let context = stack.viewContext
        let request = FavoriteGameEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %lld", Int64(gameID))

        do {
            let matches = try context.fetch(request)
            guard !matches.isEmpty else { return }
            matches.forEach { context.delete($0) }
            stack.saveContext()
            notificationCenter.post(name: .favoritesDidChange, object: nil)
        } catch {
            assertionFailure("Gagal menghapus favorit dengan id \(gameID): \(error.localizedDescription)")
        }
    }

    private func fetchEntity(by gameID: Int) -> FavoriteGameEntity? {
        let request = FavoriteGameEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %lld", Int64(gameID))
        request.fetchLimit = 1
        return try? stack.viewContext.fetch(request).first
    }
}
