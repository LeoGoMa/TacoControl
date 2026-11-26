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

    init(id: UUID, cliente: String?, estado: String, totalCentavos: Int, creado: Date, entregado: Date?) {
        self.id = id
        self.cliente = cliente
        self.estado = estado
        self.totalCentavos = totalCentavos
        self.creado = creado
        self.entregado = entregado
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
        ArticuloLocal.borrarHuerfanos(conservando: ids, en: context)

        for pedido in pedidos {
            copiar(pedido, a: guardados.first(where: { $0.id == pedido.id }), en: context)
        }

        try? context.save()
    }

    private static func copiar(_ pedido: Order, a local: PedidoLocal?, en context: ModelContext) {
        if let local {
            local.cliente = pedido.customerName
            local.estado = pedido.status
            local.totalCentavos = pedido.totalCents
            local.creado = pedido.createdAt
            local.entregado = pedido.deliveredAt
        } else {
            context.insert(PedidoLocal(id: pedido.id, cliente: pedido.customerName, estado: pedido.status, totalCentavos: pedido.totalCents, creado: pedido.createdAt, entregado: pedido.deliveredAt))
        }

        ArticuloLocal.guardar(pedido.items, de: pedido.id, en: context)
    }
}
