import Foundation

struct Product: Codable, Identifiable {
    let id: UUID
    let name: String
    let isActive: Bool
}
