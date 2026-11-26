import Foundation

struct Dish: Codable, Identifiable {
    let id: UUID
    let productId: UUID
    let meatId: UUID
    let name: String
    let priceCents: Int
}
