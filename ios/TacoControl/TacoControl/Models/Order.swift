import Foundation

enum EstadoPedido: String, CaseIterable, Identifiable {
    case pending
    case delivered

    var id: String { rawValue }

    var titulo: String {
        switch self {
        case .pending: return "Pendiente"
        case .delivered: return "Entregado"
        }
    }
}

struct OrderItem: Codable, Identifiable {
    let id: UUID
    let productId: UUID
    let productName: String
    let unitPriceCents: Int
    let quantity: Int
    let lineTotalCents: Int
}

struct Order: Codable, Identifiable {
    let id: UUID
    let customerName: String?
    let status: String
    let totalCents: Int
    let createdAt: Date
    let deliveredAt: Date?
    let items: [OrderItem]
}

struct NewOrderItem: Codable {
    let productId: UUID
    let quantity: Int
}

struct NewOrderRequest: Codable {
    let id: UUID
    let customerName: String?
    let items: [NewOrderItem]
}

struct CambioEstado: Codable {
    let status: String
}
