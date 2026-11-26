import SwiftUI
import SwiftData

@MainActor
final class MenuViewModel: ObservableObject {
    @Published var cargando = false
    @Published var sinConexion = false
    @Published var mensajeError: String?

    private let service = TacoService()

    func cargar(context: ModelContext) async {
        cargando = true

        do {
            let carnes = try await service.obtenerCarnes()
            let productos = try await service.obtenerProductos()
            let platillos = try await service.obtenerPlatillos()
            CarneLocal.guardar(carnes, en: context)
            ProductoLocal.guardar(productos, en: context)
            PlatilloLocal.guardar(platillos, en: context)
            sinConexion = false
            mensajeError = nil
        } catch let error as URLError {
            if error.code != .cancelled {
                sinConexion = true
                mensajeError = nil
            }
        } catch is CancellationError {
            // .task y .refreshable cancelan la carga al salir de la vista; no es un error
        } catch {
            sinConexion = false
            mensajeError = error.localizedDescription
        }

        cargando = false
    }

    func cambiarCarne(_ carne: CarneLocal, activa: Bool, context: ModelContext) async -> Bool {
        cargando = true
        mensajeError = nil
        var guardado = false

        do {
            let respuesta = try await service.cambiarCarne(id: carne.id, activa: activa)
            carne.activa = respuesta.isActive
            try? context.save()
            guardado = true
        } catch {
            mensajeError = textoDeError(error)
        }

        cargando = false
        return guardado
    }

    func cambiarProducto(_ producto: ProductoLocal, activo: Bool, context: ModelContext) async -> Bool {
        cargando = true
        mensajeError = nil
        var guardado = false

        do {
            let respuesta = try await service.cambiarProducto(id: producto.id, activo: activo)
            producto.activo = respuesta.isActive
            try? context.save()
            guardado = true
        } catch {
            mensajeError = textoDeError(error)
        }

        cargando = false
        return guardado
    }

    // Al guardar no hay datos guardados que mostrar en su lugar: sin red también se avisa con texto
    private func textoDeError(_ error: Error) -> String {
        if error is URLError {
            return "Sin conexión: no se pudo guardar. Intenta de nuevo."
        }
        return error.localizedDescription
    }
}
