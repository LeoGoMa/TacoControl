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
            let productos = try await service.obtenerProductos()
            ProductoLocal.guardar(productos, en: context)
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
}
