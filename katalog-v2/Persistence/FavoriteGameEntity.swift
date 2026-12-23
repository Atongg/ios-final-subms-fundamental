import CoreData
import Foundation

@objc(FavoriteGameEntity)
final class FavoriteGameEntity: NSManagedObject {
    @NSManaged var id: Int64
    @NSManaged var name: String
    @NSManaged var released: String?
    @NSManaged var backgroundImage: String?
    @NSManaged var rating: Double
    @NSManaged var ratingsCount: NSNumber?
    @NSManaged var metacritic: NSNumber?
    @NSManaged var createdAt: Date
}

extension FavoriteGameEntity {
    @nonobjc class func fetchRequest() -> NSFetchRequest<FavoriteGameEntity> {
        NSFetchRequest<FavoriteGameEntity>(entityName: "FavoriteGameEntity")
    }

    func update(from game: Game, createdAt: Date = Date()) {
        self.id = Int64(game.id)
        self.name = game.name
        self.released = game.released
        self.backgroundImage = game.backgroundImage
        self.rating = game.rating
        self.ratingsCount = game.ratingsCount.map { NSNumber(value: $0) }
        self.metacritic = game.metacritic.map { NSNumber(value: $0) }
        self.createdAt = createdAt
    }

    func toGame() -> Game {
        Game(
            id: Int(id),
            name: name,
            released: released,
            backgroundImage: backgroundImage,
            rating: rating,
            ratingsCount: ratingsCount?.intValue,
            metacritic: metacritic?.intValue,
            genres: nil,
            platforms: nil
        )
    }
}
