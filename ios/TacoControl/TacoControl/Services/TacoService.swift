import Foundation

enum ErrorAPI: LocalizedError {
    case servidor(String)
    case respuestaInvalida

    var errorDescription: String? {
        switch self {
        case .servidor(let mensaje): return mensaje
        case .respuestaInvalida: return "La respuesta del servidor no es válida."
        }
    }
}

private struct RespuestaError: Codable {
    let error: String
}

final class TacoService {
    func obtenerCarnes() async throws -> [Meat] {
        try await pedir("/api/meats")
    }

    func obtenerProductos() async throws -> [Product] {
        try await pedir("/api/products")
    }

    func obtenerPlatillos() async throws -> [Dish] {
        try await pedir("/api/dishes")
    }

    func cambiarCarne(id: UUID, activa: Bool) async throws -> Meat {
        try await pedir("/api/meats/\(id.uuidString)", metodo: "PATCH", cuerpo: json(CambioActivo(isActive: activa)))
    }

    func cambiarProducto(id: UUID, activo: Bool) async throws -> Product {
        try await pedir("/api/products/\(id.uuidString)", metodo: "PATCH", cuerpo: json(CambioActivo(isActive: activo)))
    }

    func obtenerPedidos() async throws -> [Order] {
        try await pedir("/api/orders")
    }

    func crearPedido(_ pedido: NewOrderRequest) async throws -> Order {
        try await pedir("/api/orders", metodo: "POST", cuerpo: json(pedido))
    }

    func cambiarEstado(id: UUID, estado: EstadoPedido) async throws -> Order {
        try await pedir("/api/orders/\(id.uuidString)/status", metodo: "PATCH", cuerpo: json(CambioEstado(status: estado.rawValue)))
    }

    func obtenerVentasHoy() async throws -> SalesToday {
        try await pedir("/api/sales/today")
    }

    private func json<T: Encodable>(_ valor: T) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(valor)
    }

    // Los URLError de URLSession se dejan pasar: las vistas los usan para saber que no hay conexión
    private func pedir<T: Decodable>(_ ruta: String, metodo: String = "GET", cuerpo: Data? = nil) async throws -> T {
        guard let url = URL(string: "\(APIConfig.baseURL)\(ruta)") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = metodo
        request.timeoutInterval = 15
        if let cuerpo {
            request.httpBody = cuerpo
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw ErrorAPI.respuestaInvalida
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        guard (200...299).contains(http.statusCode) else {
            if let respuesta = try? decoder.decode(RespuestaError.self, from: data) {
                throw ErrorAPI.servidor(respuesta.error)
            }
            throw ErrorAPI.servidor("El servidor respondió con el código \(http.statusCode).")
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            #if DEBUG
            print("No se pudo leer \(metodo) \(ruta): \(error)")
            #endif
            throw ErrorAPI.respuestaInvalida
        }
    }
}
