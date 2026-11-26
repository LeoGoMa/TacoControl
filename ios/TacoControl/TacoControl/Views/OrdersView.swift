import SwiftUI
import SwiftData

struct OrdersView: View {
    @StateObject private var vm = PedidosViewModel()
    @Environment(\.modelContext) private var context
    @Query(sort: \PedidoLocal.creado, order: .reverse) private var pedidos: [PedidoLocal]
    @Query private var articulos: [ArticuloLocal]
    @State private var soloPendientes = false
    @State private var mostrarNuevo = false

    private var pedidosVisibles: [PedidoLocal] {
        soloPendientes ? pedidos.filter { $0.estado == EstadoPedido.pending.rawValue } : pedidos
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if vm.sinConexion {
                    AvisoSinConexion()
                }

                if let mensaje = vm.mensajeError {
                    MensajeError(texto: mensaje)
                        .padding([.horizontal, .top])
                }

                Toggle("Solo pendientes", isOn: $soloPendientes)
                    .font(.headline)
                    .foregroundStyle(.carbon)
                    .tint(.verdeTaco)
                    .padding()
                    .background(.blanco)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding([.horizontal, .top])

                List(pedidosVisibles) { pedido in
                    NavigationLink {
                        OrderDetailView(pedido: pedido, vm: vm)
                    } label: {
                        OrderCardView(cliente: pedido.cliente, estado: pedido.estado, totalCentavos: pedido.totalCentavos, creado: pedido.creado, numeroArticulos: articulos.filter { $0.pedidoId == pedido.id }.count)
                    }
                    .listRowBackground(Color.blanco)
                }
                .scrollContentBackground(.hidden)
                .overlay {
                    if vm.cargando && pedidos.isEmpty {
                        ProgressView()
                    } else if pedidosVisibles.isEmpty {
                        ContentUnavailableView("Sin pedidos", systemImage: "list.clipboard", description: Text("Toca + para crear uno."))
                    }
                }
                .refreshable {
                    await vm.cargar(context: context)
                }
            }
            .background(.crema)
            .navigationTitle("Pedidos")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        mostrarNuevo = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Nuevo pedido")
                }
            }
            // Si se perdió la respuesta al guardar, la recarga muestra el pedido que sí llegó
            .sheet(isPresented: $mostrarNuevo, onDismiss: { Task { await vm.cargar(context: context) } }) {
                NewOrderView(vm: vm)
            }
        }
        .task {
            await vm.cargar(context: context)
        }
    }
}

#Preview {
    OrdersView()
        .modelContainer(for: [CarneLocal.self, ProductoLocal.self, PlatilloLocal.self, PedidoLocal.self, ArticuloLocal.self], inMemory: true)
}
