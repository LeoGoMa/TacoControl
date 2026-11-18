import Foundation

extension Int {
    // Con enteros y no NumberFormatter, para que dé lo mismo en cualquier región
    var comoPesos: String {
        String(format: "$%ld.%02ld", self / 100, self % 100)
    }
}
