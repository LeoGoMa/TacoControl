import Foundation
import SwiftData

@Model
final class PedidoLocal {
    @Attribute(.unique) var id: UUID
    var cliente: String?
    var estado: String
    var totalCentavos: Int
    var creado: Date
    var entregado: Date?
    var articulosJSON: Data

    init(id: UUID, cliente: String?, estado: String, totalCentavos: Int, creado: Date, entregado: Date?, articulosJSON: Data) {
        self.id = id
        self.cliente = cliente
        self.estado = estado
        self.totalCentavos = totalCentavos
        self.creado = creado
        self.entregado = entregado
        self.articulosJSON = articulosJSON
    }

    var articulos: [OrderItem] {
        (try? JSONDecoder().decode([OrderItem].self, from: articulosJSON)) ?? []
    }

    static func guardar(_ pedido: Order, en context: ModelContext) {
        let id = pedido.id
        let descriptor = FetchDescriptor<PedidoLocal>(predicate: #Predicate<PedidoLocal> { $0.id == id })
        let existente = (try? context.fetch(descriptor))?.first
        copiar(pedido, a: existente, en: context)
        try? context.save()
    }

    static func reemplazarTodos(_ pedidos: [Order], en context: ModelContext) {
        let ids = Set(pedidos.map { $0.id })
        let guardados = (try? context.fetch(FetchDescriptor<PedidoLocal>())) ?? []

        for local in guardados where !ids.contains(local.id) {
            context.delete(local)
        }

        for pedido in pedidos {
            copiar(pedido, a: guardados.first(where: { $0.id == pedido.id }), en: context)
        }

        try? context.save()
    }

    private static func copiar(_ pedido: Order, a local: PedidoLocal?, en context: ModelContext) {
        let articulosJSON = (try? JSONEncoder().encode(pedido.items)) ?? Data()

        if let local {
            local.cliente = pedido.customerName
            local.estado = pedido.status
            local.totalCentavos = pedido.totalCents
            local.creado = pedido.createdAt
            local.entregado = pedido.deliveredAt
            local.articulosJSON = articulosJSON
        } else {
            context.insert(PedidoLocal(id: pedido.id, cliente: pedido.customerName, estado: pedido.status, totalCentavos: pedido.totalCents, creado: pedido.createdAt, entregado: pedido.deliveredAt, articulosJSON: articulosJSON))
        }
    }
}
