import Foundation
import SwiftData

@Model
final class CarneLocal {
    @Attribute(.unique) var id: UUID
    var nombre: String
    var activa: Bool

    init(id: UUID, nombre: String, activa: Bool) {
        self.id = id
        self.nombre = nombre
        self.activa = activa
    }

    static func guardar(_ carnes: [Meat], en context: ModelContext) {
        let ids = Set(carnes.map { $0.id })
        let guardadas = (try? context.fetch(FetchDescriptor<CarneLocal>())) ?? []

        for local in guardadas where !ids.contains(local.id) {
            context.delete(local)
        }

        for carne in carnes {
            if let local = guardadas.first(where: { $0.id == carne.id }) {
                local.nombre = carne.name
                local.activa = carne.isActive
            } else {
                context.insert(CarneLocal(id: carne.id, nombre: carne.name, activa: carne.isActive))
            }
        }

        try? context.save()
    }
}
