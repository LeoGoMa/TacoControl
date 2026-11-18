import SwiftUI
import SwiftData

struct NewOrderView: View {
    @ObservedObject var vm: PedidosViewModel
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<ProductoLocal> { $0.activo == true }, sort: \ProductoLocal.nombre)
    private var productos: [ProductoLocal]

    // Un solo id por hoja: si se reintenta, el servidor reconoce el mismo pedido y no lo duplica
    @State private var idPedido = UUID()
    @State private var cliente = ""
    @State private var productoSeleccionado: UUID?
    @State private var cantidad = 1
    @State private var lineas: [LineaNueva] = []

    private var total: Int {
        lineas.reduce(0) { $0 + $1.precioCentavos * $1.cantidad }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Cliente") {
                    TextField("Cliente (opcional)", text: $cliente)
                }
                .listRowBackground(Color.blanco)

                Section("Agregar artículo") {
                    Picker("Producto", selection: $productoSeleccionado) {
                        ForEach(productos) { producto in
                            Text("\(producto.nombre) · \(producto.precioCentavos.comoPesos)")
                                .tag(Optional(producto.id))
                        }
                    }
                    Stepper("Cantidad: \(cantidad)", value: $cantidad, in: 1...99)
                    PrimaryActionButton(titulo: "Agregar", icono: "plus", cargando: false) {
                        agregar()
                    }
                    .disabled(productoSeleccionado == nil)
                }
                .listRowBackground(Color.blanco)

                Section("Artículos") {
                    ForEach(lineas) { linea in
                        HStack {
                            Text("\(linea.cantidad) × \(linea.nombre)")
                            Spacer()
                            Text((linea.precioCentavos * linea.cantidad).comoPesos)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .onDelete { indices in
                        lineas.remove(atOffsets: indices)
                    }
                    HStack {
                        Text("Total")
                            .font(.headline)
                        Spacer()
                        Text(total.comoPesos)
                            .font(.headline)
                            .foregroundStyle(.verdeTaco)
                    }
                }
                .listRowBackground(Color.blanco)

                Section {
                    PrimaryActionButton(titulo: "Guardar pedido", icono: "tray.and.arrow.down", cargando: vm.cargando) {
                        Task { await guardar() }
                    }
                    .disabled(lineas.isEmpty || vm.cargando)
                } footer: {
                    if let mensaje = vm.mensajeError {
                        Text(mensaje)
                            .font(.callout)
                            .foregroundStyle(.red)
                    }
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }
            .scrollContentBackground(.hidden)
            .background(.crema)
            .navigationTitle("Nuevo pedido")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                    .disabled(vm.cargando)
                }
            }
            .onAppear {
                vm.mensajeError = nil
                productoSeleccionado = productos.first?.id
            }
        }
        // La hoja es otra presentación y puede no heredar el modo claro de HomeView
        .preferredColorScheme(.light)
        // Si se cierra mientras guarda, el pedido pudo llegar al servidor sin que la app lo sepa
        .interactiveDismissDisabled(vm.cargando)
    }

    private func agregar() {
        guard let producto = productos.first(where: { $0.id == productoSeleccionado }) else { return }

        if let indice = lineas.firstIndex(where: { $0.productId == producto.id }) {
            lineas[indice].cantidad = min(lineas[indice].cantidad + cantidad, 99)
        } else {
            lineas.append(LineaNueva(productId: producto.id, nombre: producto.nombre, precioCentavos: producto.precioCentavos, cantidad: cantidad))
        }
    }

    private func guardar() async {
        let nombre = cliente.trimmingCharacters(in: .whitespacesAndNewlines)
        let pedido = NewOrderRequest(
            id: idPedido,
            customerName: nombre.isEmpty ? nil : nombre,
            items: lineas.map { NewOrderItem(productId: $0.productId, quantity: $0.cantidad) }
        )

        if await vm.crear(pedido, context: context) {
            dismiss()
        }
    }
}

private struct LineaNueva: Identifiable {
    let productId: UUID
    let nombre: String
    let precioCentavos: Int
    var cantidad: Int

    var id: UUID { productId }
}

#Preview {
    // SwiftData necesita un contenedor antes de crear los productos
    let container = try! ModelContainer(for: ProductoLocal.self, PedidoLocal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    container.mainContext.insert(ProductoLocal(id: UUID(), nombre: "Pastor", precioCentavos: 1800, activo: true))
    container.mainContext.insert(ProductoLocal(id: UUID(), nombre: "Suadero", precioCentavos: 2000, activo: true))

    return NewOrderView(vm: PedidosViewModel())
        .modelContainer(container)
}
