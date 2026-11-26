import Foundation
import SwiftData

@Model
final class ArticuloLocal {
    @Attribute(.unique) var id: UUID
    var pedidoId: UUID
    var platilloId: UUID
    var nombre: String
    var precioUnitarioCentavos: Int
    var cantidad: Int
    var totalLineaCentavos: Int

    init(id: UUID, pedidoId: UUID, platilloId: UUID, nombre: String, precioUnitarioCentavos: Int, cantidad: Int, totalLineaCentavos: Int) {
        self.id = id
        self.pedidoId = pedidoId
        self.platilloId = platilloId
        self.nombre = nombre
        self.precioUnitarioCentavos = precioUnitarioCentavos
        self.cantidad = cantidad
        self.totalLineaCentavos = totalLineaCentavos
    }

    // Sin save: lo hace PedidoLocal al terminar
    static func guardar(_ articulos: [OrderItem], de pedidoId: UUID, en context: ModelContext) {
        let descriptor = FetchDescriptor<ArticuloLocal>(predicate: #Predicate<ArticuloLocal> { $0.pedidoId == pedidoId })
        let guardados = (try? context.fetch(descriptor)) ?? []

        for articulo in articulos {
            if let local = guardados.first(where: { $0.id == articulo.id }) {
                local.platilloId = articulo.dishId
                local.nombre = articulo.dishName
                local.precioUnitarioCentavos = articulo.unitPriceCents
                local.cantidad = articulo.quantity
                local.totalLineaCentavos = articulo.lineTotalCents
            } else {
                context.insert(ArticuloLocal(id: articulo.id, pedidoId: pedidoId, platilloId: articulo.dishId, nombre: articulo.dishName, precioUnitarioCentavos: articulo.unitPriceCents, cantidad: articulo.quantity, totalLineaCentavos: articulo.lineTotalCents))
            }
        }
    }

    static func borrarHuerfanos(conservando pedidoIds: Set<UUID>, en context: ModelContext) {
        let guardados = (try? context.fetch(FetchDescriptor<ArticuloLocal>())) ?? []

        for local in guardados where !pedidoIds.contains(local.pedidoId) {
            context.delete(local)
        }
    }
}
