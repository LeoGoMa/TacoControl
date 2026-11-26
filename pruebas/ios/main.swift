import Foundation

let carpeta = CommandLine.arguments[1]
let decoder = JSONDecoder()
decoder.dateDecodingStrategy = .iso8601

func leer<T: Decodable>(_ tipo: T.Type, _ archivo: String) -> T {
    let data = FileManager.default.contents(atPath: carpeta + "/" + archivo)!
    return try! decoder.decode(tipo, from: data)
}

let carnes = leer([Meat].self, "meats.json")
precondition(carnes.count == 3)

let productos = leer([Product].self, "products.json")
precondition(productos.count == 5)

let platillos = leer([Dish].self, "dishes.json")
precondition(platillos.count == 15)
precondition(platillos.first { $0.name == "Torta de pastor" }?.priceCents == 6000)

let carne = leer(Meat.self, "meat.json")
precondition(carne.name == "Pastor" && carne.isActive)

let pedido = leer(Order.self, "order.json")
precondition(pedido.totalCents == pedido.items.reduce(0) { $0 + $1.lineTotalCents })
precondition(pedido.items[0].dishName == "Torta de pastor")
precondition(EstadoPedido(rawValue: pedido.status) == .pending)
precondition(pedido.deliveredAt == nil)
precondition(pedido.createdAt.timeIntervalSince1970 > 0)
precondition(pedido.customerName == "Prueba automática iOS")

let pedidos = leer([Order].self, "orders.json")
precondition(pedidos.contains { $0.id == pedido.id })

let ventas = leer(SalesToday.self, "sales.json")
precondition(ventas.timeZone == "America/Mexico_City")

let respuestaError = leer([String: String].self, "error.json")
precondition(respuestaError["error"] == "Pedido no encontrado")

precondition(1800.comoPesos == "$18.00")
precondition(5800.comoPesos == "$58.00")
precondition(0.comoPesos == "$0.00")
precondition(EstadoPedido.pending.titulo == "Pendiente" && EstadoPedido.delivered.titulo == "Entregado")

let encoder = JSONEncoder()
let peticion = NewOrderRequest(id: UUID(), customerName: nil, items: [NewOrderItem(dishId: platillos[0].id, quantity: 2)])
let json = String(data: try! encoder.encode(peticion), encoding: .utf8)!
precondition(!json.contains("customerName"))
for llave in ["\"id\"", "\"items\"", "\"dishId\"", "\"quantity\""] {
    precondition(json.contains(llave))
}
let cambio = String(data: try! encoder.encode(CambioEstado(status: EstadoPedido.delivered.rawValue)), encoding: .utf8)!
precondition(cambio == "{\"status\":\"delivered\"}")
let activo = String(data: try! encoder.encode(CambioActivo(isActive: false)), encoding: .utf8)!
precondition(activo == "{\"isActive\":false}")

print("CONTRATO OK")
