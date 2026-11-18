import Foundation

struct Product: Codable, Identifiable {
    let id: UUID
    let name: String
    let priceCents: Int
    let isActive: Bool
}
