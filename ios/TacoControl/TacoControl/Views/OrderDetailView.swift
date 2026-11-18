import SwiftUI
import SwiftData

struct OrderDetailView: View {
    let pedido: PedidoLocal
    @ObservedObject var vm: PedidosViewModel
    @Environment(\.modelContext) private var context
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
                    Text(mensaje)
                        .font(.callout)
                        .foregroundStyle(.red)
                }
            }
            .listRowBackground(Color.blanco)

            Section("Artículos") {
                ForEach(pedido.articulos) { articulo in
                    HStack {
                        Text("\(articulo.quantity) × \(articulo.productName)")
                            .foregroundStyle(.carbon)
                        Spacer()
                        Text(articulo.lineTotalCents.comoPesos)
                            .foregroundStyle(.secondary)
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
    let container = try! ModelContainer(for: ProductoLocal.self, PedidoLocal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let articulos = [
        OrderItem(id: UUID(), productId: UUID(), productName: "Pastor", unitPriceCents: 1800, quantity: 2, lineTotalCents: 3600),
        OrderItem(id: UUID(), productId: UUID(), productName: "Bistec", unitPriceCents: 2200, quantity: 1, lineTotalCents: 2200)
    ]
    let pedido = PedidoLocal(id: UUID(), cliente: "Mesa 3", estado: "pending", totalCentavos: 5800, creado: Date(), entregado: nil, articulosJSON: (try? JSONEncoder().encode(articulos)) ?? Data())

    return NavigationStack {
        OrderDetailView(pedido: pedido, vm: PedidosViewModel())
    }
    .modelContainer(container)
}
