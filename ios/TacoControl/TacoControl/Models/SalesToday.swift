import Foundation

struct SalesToday: Codable {
    let date: String
    let timeZone: String
    let deliveredOrders: Int
    let totalCents: Int
}
