import SwiftUI
import SwiftData

@MainActor
final class PedidosViewModel: ObservableObject {
    @Published var cargando = false
    @Published var sinConexion = false
    @Published var mensajeError: String?

    private let service = TacoService()

    func cargar(context: ModelContext) async {
        cargando = true

        do {
            let pedidos = try await service.obtenerPedidos()
            PedidoLocal.reemplazarTodos(pedidos, en: context)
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

    func crear(_ pedido: NewOrderRequest, context: ModelContext) async -> Bool {
        cargando = true
        mensajeError = nil
        var guardado = false

        do {
            let respuesta = try await service.crearPedido(pedido)
            PedidoLocal.guardar(respuesta, en: context)
            guardado = true
        } catch {
            mensajeError = textoDeError(error)
        }

        cargando = false
        return guardado
    }

    func cambiarEstado(_ pedido: PedidoLocal, a estado: EstadoPedido, context: ModelContext) async -> Bool {
        cargando = true
        mensajeError = nil
        var guardado = false

        do {
            let respuesta = try await service.cambiarEstado(id: pedido.id, estado: estado)
            PedidoLocal.guardar(respuesta, en: context)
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
