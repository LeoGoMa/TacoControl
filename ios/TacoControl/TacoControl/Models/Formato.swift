import Foundation

extension Int {
    // Con enteros y no NumberFormatter, para que dé lo mismo en cualquier región
    var comoPesos: String {
        String(format: "$%ld.%02ld", self / 100, self % 100)
    }
}

extension Date {
    // es_MX fijo para que la fecha salga en español aunque el simulador esté en inglés
    var comoFecha: String {
        formatted(.dateTime.day().month(.abbreviated).hour().minute().locale(Locale(identifier: "es_MX")))
    }
}
