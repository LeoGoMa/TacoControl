import Foundation
import SwiftData

@Model
final class PlatilloLocal {
    @Attribute(.unique) var id: UUID
    var productoId: UUID
    var carneId: UUID
    var nombre: String
    var precioCentavos: Int

    init(id: UUID, productoId: UUID, carneId: UUID, nombre: String, precioCentavos: Int) {
        self.id = id
        self.productoId = productoId
        self.carneId = carneId
        self.nombre = nombre
        self.precioCentavos = precioCentavos
    }

    static func guardar(_ platillos: [Dish], en context: ModelContext) {
        let ids = Set(platillos.map { $0.id })
        let guardados = (try? context.fetch(FetchDescriptor<PlatilloLocal>())) ?? []

        for local in guardados where !ids.contains(local.id) {
            context.delete(local)
        }

        for platillo in platillos {
            if let local = guardados.first(where: { $0.id == platillo.id }) {
                local.productoId = platillo.productId
                local.carneId = platillo.meatId
                local.nombre = platillo.name
                local.precioCentavos = platillo.priceCents
            } else {
                context.insert(PlatilloLocal(id: platillo.id, productoId: platillo.productId, carneId: platillo.meatId, nombre: platillo.name, precioCentavos: platillo.priceCents))
            }
        }

        try? context.save()
    }
}
