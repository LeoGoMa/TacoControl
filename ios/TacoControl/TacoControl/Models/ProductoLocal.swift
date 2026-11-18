import Foundation
import SwiftData

@Model
final class ProductoLocal {
    @Attribute(.unique) var id: UUID
    var nombre: String
    var precioCentavos: Int
    var activo: Bool

    init(id: UUID, nombre: String, precioCentavos: Int, activo: Bool) {
        self.id = id
        self.nombre = nombre
        self.precioCentavos = precioCentavos
        self.activo = activo
    }

    static func guardar(_ productos: [Product], en context: ModelContext) {
        let ids = Set(productos.map { $0.id })
        let guardados = (try? context.fetch(FetchDescriptor<ProductoLocal>())) ?? []

        for local in guardados where !ids.contains(local.id) {
            context.delete(local)
        }

        for producto in productos {
            if let local = guardados.first(where: { $0.id == producto.id }) {
                local.nombre = producto.name
                local.precioCentavos = producto.priceCents
                local.activo = producto.isActive
            } else {
                context.insert(ProductoLocal(id: producto.id, nombre: producto.name, precioCentavos: producto.priceCents, activo: producto.isActive))
            }
        }

        try? context.save()
    }
}
