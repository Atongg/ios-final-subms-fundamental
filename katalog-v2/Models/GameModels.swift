import Foundation

struct GameListResponse: Decodable {
    let count: Int?
    let next: String?
    let previous: String?
    let results: [Game]
}

struct Game: Decodable {
    let id: Int
    let name: String
    let released: String?
    let backgroundImage: String?
    let rating: Double
    let ratingsCount: Int?
    let metacritic: Int?
    let genres: [NamedItem]?
    let platforms: [PlatformWrapper]?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case released
        case backgroundImage = "background_image"
        case rating
        case ratingsCount = "ratings_count"
        case metacritic
        case genres
        case platforms
    }
}

struct GameDetail: Decodable {
    let id: Int
    let name: String
    let descriptionRaw: String?
    let released: String?
    let backgroundImage: String?
    let backgroundImageAdditional: String?
    let rating: Double
    let ratingsCount: Int?
    let metacritic: Int?
    let playtime: Int?
    let website: String?
    let genres: [NamedItem]?
    let developers: [NamedItem]?
    let publishers: [NamedItem]?
    let platforms: [PlatformWrapper]?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case descriptionRaw = "description_raw"
        case released
        case backgroundImage = "background_image"
        case backgroundImageAdditional = "background_image_additional"
        case rating
        case ratingsCount = "ratings_count"
        case metacritic
        case playtime
        case website
        case genres
        case developers
        case publishers
        case platforms
    }
}

struct NamedItem: Decodable {
    let id: Int
    let name: String
    let slug: String?
}

struct PlatformWrapper: Decodable {
    let platform: NamedItem
}

extension Game {
    init(detail: GameDetail) {
        self.init(
            id: detail.id,
            name: detail.name,
            released: detail.released,
            backgroundImage: detail.backgroundImage,
            rating: detail.rating,
            ratingsCount: detail.ratingsCount,
            metacritic: detail.metacritic,
            genres: detail.genres,
            platforms: detail.platforms
        )
    }
}
