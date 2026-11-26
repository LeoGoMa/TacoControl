import Foundation

struct Meat: Codable, Identifiable {
    let id: UUID
    let name: String
    let isActive: Bool
}

struct CambioActivo: Codable {
    let isActive: Bool
}
