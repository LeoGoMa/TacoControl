import SwiftUI

@MainActor
final class VentasViewModel: ObservableObject {
    @Published var ventas: SalesToday?
    @Published var cargando = false
    @Published var sinConexion = false
    @Published var mensajeError: String?

    private let service = TacoService()

    func cargar() async {
        cargando = true

        do {
            ventas = try await service.obtenerVentasHoy()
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
