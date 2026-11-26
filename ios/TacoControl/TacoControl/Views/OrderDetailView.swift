import SwiftUI
import SwiftData

struct OrderDetailView: View {
    let pedido: PedidoLocal
    @ObservedObject var vm: PedidosViewModel
    @Environment(\.modelContext) private var context
    @Query(sort: \ArticuloLocal.nombre) private var todosLosArticulos: [ArticuloLocal]
    @State private var estadoElegido: EstadoPedido?

    // Mientras se guarda muestra lo elegido; al terminar vuelve a lo guardado, así que si el PATCH falla regresa solo
    private var estado: Binding<EstadoPedido> {
        Binding(
            get: { estadoElegido ?? EstadoPedido(rawValue: pedido.estado) ?? .pending },
            set: { nuevo in
                estadoElegido = nuevo
                Task {
                    _ = await vm.cambiarEstado(pedido, a: nuevo, context: context)
                    estadoElegido = nil
                }
            }
        )
    }

    private var articulos: [ArticuloLocal] {
        todosLosArticulos.filter { $0.pedidoId == pedido.id }
    }

    var body: some View {
        List {
            Section {
                Picker("Estado", selection: estado) {
                    ForEach(EstadoPedido.allCases) { opcion in
                        Text(opcion.titulo).tag(opcion)
                    }
                }
                .pickerStyle(.segmented)
                .disabled(vm.cargando)

                if let mensaje = vm.mensajeError {
                    MensajeError(texto: mensaje)
                }
            }
            .listRowBackground(Color.blanco)

            Section("Artículos") {
                ForEach(articulos) { articulo in
                    HStack {
                        Text("\(articulo.cantidad) × \(articulo.nombre)")
                            .foregroundStyle(.carbon)
                        Spacer()
                        Text(articulo.totalLineaCentavos.comoPesos)
                            .foregroundStyle(Color.carbon.opacity(0.6))
                    }
                }
                HStack {
                    Text("Total")
                        .font(.headline)
                        .foregroundStyle(.carbon)
                    Spacer()
                    Text(pedido.totalCentavos.comoPesos)
                        .font(.headline)
                        .foregroundStyle(.verdeTaco)
                }
            }
            .listRowBackground(Color.blanco)

            Section("Fechas") {
                LabeledContent("Creado", value: pedido.creado.comoFecha)
                if let entregado = pedido.entregado {
                    LabeledContent("Entregado", value: entregado.comoFecha)
                }
            }
            .listRowBackground(Color.blanco)
        }
        .scrollContentBackground(.hidden)
        .background(.crema)
        .navigationTitle(pedido.cliente ?? "Sin nombre")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            vm.mensajeError = nil
        }
    }
}

#Preview {
    // SwiftData necesita un contenedor antes de crear el pedido
    let container = try! ModelContainer(for: CarneLocal.self, ProductoLocal.self, PlatilloLocal.self, PedidoLocal.self, ArticuloLocal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let pedido = PedidoLocal(id: UUID(), cliente: "Mesa 3", estado: "pending", totalCentavos: 17400, creado: Date(), entregado: nil)
    container.mainContext.insert(pedido)
    container.mainContext.insert(ArticuloLocal(id: UUID(), pedidoId: pedido.id, platilloId: UUID(), nombre: "Torta de pastor", precioUnitarioCentavos: 6000, cantidad: 2, totalLineaCentavos: 12000))
    container.mainContext.insert(ArticuloLocal(id: UUID(), pedidoId: pedido.id, platilloId: UUID(), nombre: "Taco de bistec", precioUnitarioCentavos: 2200, cantidad: 1, totalLineaCentavos: 2200))
    container.mainContext.insert(ArticuloLocal(id: UUID(), pedidoId: pedido.id, platilloId: UUID(), nombre: "Volcán de suadero", precioUnitarioCentavos: 3200, cantidad: 1, totalLineaCentavos: 3200))

    return NavigationStack {
        OrderDetailView(pedido: pedido, vm: PedidosViewModel())
    }
    .modelContainer(container)
}
