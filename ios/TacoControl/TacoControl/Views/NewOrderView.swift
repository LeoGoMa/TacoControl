import SwiftUI
import SwiftData

struct NewOrderView: View {
    @ObservedObject var vm: PedidosViewModel
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<ProductoLocal> { $0.activo == true }, sort: \ProductoLocal.nombre)
    private var productos: [ProductoLocal]
    @Query(filter: #Predicate<CarneLocal> { $0.activa == true }, sort: \CarneLocal.nombre)
    private var carnes: [CarneLocal]
    @Query private var platillos: [PlatilloLocal]

    // Un solo id por hoja: si se reintenta, el servidor reconoce el mismo pedido y no lo duplica
    @State private var idPedido = UUID()
    @State private var cliente = ""
    @State private var productoSeleccionado: UUID?
    @State private var carneSeleccionada: UUID?
    @State private var cantidad = 1
    @State private var lineas: [LineaNueva] = []

    private var total: Int {
        lineas.reduce(0) { $0 + $1.precioCentavos * $1.cantidad }
    }

    private var platilloElegido: PlatilloLocal? {
        platillos.first { $0.productoId == productoSeleccionado && $0.carneId == carneSeleccionada }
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
                            Text(producto.nombre)
                                .tag(Optional(producto.id))
                        }
                    }
                    Picker("Carne", selection: $carneSeleccionada) {
                        ForEach(carnes) { carne in
                            Text(carne.nombre)
                                .tag(Optional(carne.id))
                        }
                    }
                    if let platillo = platilloElegido {
                        HStack {
                            Text(platillo.nombre)
                            Spacer()
                            Text(platillo.precioCentavos.comoPesos)
                                .foregroundStyle(Color.carbon.opacity(0.6))
                        }
                    }
                    Stepper("Cantidad: \(cantidad)", value: $cantidad, in: 1...99)
                    PrimaryActionButton(titulo: "Agregar", icono: "plus", cargando: false) {
                        agregar()
                    }
                    .disabled(platilloElegido == nil)
                }
                .listRowBackground(Color.blanco)

                Section("Artículos") {
                    ForEach(lineas) { linea in
                        HStack {
                            Text("\(linea.cantidad) × \(linea.nombre)")
                            Spacer()
                            Text((linea.precioCentavos * linea.cantidad).comoPesos)
                                .foregroundStyle(Color.carbon.opacity(0.6))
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
                        MensajeError(texto: mensaje)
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
                carneSeleccionada = carnes.first?.id
            }
        }
        // La hoja es otra presentación y puede no heredar el modo claro de HomeView
        .preferredColorScheme(.light)
        // Si se cierra mientras guarda, el pedido pudo llegar al servidor sin que la app lo sepa
        .interactiveDismissDisabled(vm.cargando)
    }

    private func agregar() {
        guard let platillo = platilloElegido else { return }

        if let indice = lineas.firstIndex(where: { $0.platilloId == platillo.id }) {
            lineas[indice].cantidad = min(lineas[indice].cantidad + cantidad, 99)
        } else {
            lineas.append(LineaNueva(platilloId: platillo.id, nombre: platillo.nombre, precioCentavos: platillo.precioCentavos, cantidad: cantidad))
        }
    }

    private func guardar() async {
        let nombre = cliente.trimmingCharacters(in: .whitespacesAndNewlines)
        let pedido = NewOrderRequest(
            id: idPedido,
            customerName: nombre.isEmpty ? nil : nombre,
            items: lineas.map { NewOrderItem(dishId: $0.platilloId, quantity: $0.cantidad) }
        )

        if await vm.crear(pedido, context: context) {
            dismiss()
        }
    }
}

private struct LineaNueva: Identifiable {
    let platilloId: UUID
    let nombre: String
    let precioCentavos: Int
    var cantidad: Int

    var id: UUID { platilloId }
}

#Preview {
    // SwiftData necesita un contenedor antes de crear el menú
    let container = try! ModelContainer(for: CarneLocal.self, ProductoLocal.self, PlatilloLocal.self, PedidoLocal.self, ArticuloLocal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let taco = ProductoLocal(id: UUID(), nombre: "Taco", activo: true)
    let torta = ProductoLocal(id: UUID(), nombre: "Torta", activo: true)
    let pastor = CarneLocal(id: UUID(), nombre: "Pastor", activa: true)
    container.mainContext.insert(taco)
    container.mainContext.insert(torta)
    container.mainContext.insert(pastor)
    container.mainContext.insert(PlatilloLocal(id: UUID(), productoId: taco.id, carneId: pastor.id, nombre: "Taco de pastor", precioCentavos: 1800))
    container.mainContext.insert(PlatilloLocal(id: UUID(), productoId: torta.id, carneId: pastor.id, nombre: "Torta de pastor", precioCentavos: 6000))

    return NewOrderView(vm: PedidosViewModel())
        .modelContainer(container)
}
