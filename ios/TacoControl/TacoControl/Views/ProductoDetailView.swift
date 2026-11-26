import SwiftUI
import SwiftData

struct ProductoDetailView: View {
    let producto: ProductoLocal
    @ObservedObject var vm: MenuViewModel
    @Environment(\.modelContext) private var context
    @Query(sort: \PlatilloLocal.nombre) private var platillos: [PlatilloLocal]
    @State private var elegido: Bool?

    // Mientras se guarda muestra lo elegido; al terminar vuelve a lo guardado, así que si el PATCH falla regresa solo
    private var disponible: Binding<Bool> {
        Binding(
            get: { elegido ?? producto.activo },
            set: { nuevo in
                elegido = nuevo
                Task {
                    _ = await vm.cambiarProducto(producto, activo: nuevo, context: context)
                    elegido = nil
                }
            }
        )
    }

    var body: some View {
        List {
            Section {
                Toggle("Disponible", isOn: disponible)
                    .font(.headline)
                    .foregroundStyle(.carbon)
                    .tint(.verdeTaco)
                    .disabled(vm.cargando)

                if let mensaje = vm.mensajeError {
                    MensajeError(texto: mensaje)
                }
            }
            .listRowBackground(Color.blanco)

            Section("Platillos") {
                ForEach(platillos.filter { $0.productoId == producto.id }) { platillo in
                    ProductRowView(nombre: platillo.nombre, precioCentavos: platillo.precioCentavos)
                }
            }
            .listRowBackground(Color.blanco)
        }
        .scrollContentBackground(.hidden)
        .background(.crema)
        .navigationTitle(producto.nombre)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            vm.mensajeError = nil
        }
        .onDisappear {
            vm.mensajeError = nil
        }
    }
}

#Preview {
    // SwiftData necesita un contenedor antes de crear el producto
    let container = try! ModelContainer(for: CarneLocal.self, ProductoLocal.self, PlatilloLocal.self, PedidoLocal.self, ArticuloLocal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let producto = ProductoLocal(id: UUID(), nombre: "Torta", activo: true)
    container.mainContext.insert(producto)
    container.mainContext.insert(PlatilloLocal(id: UUID(), productoId: producto.id, carneId: UUID(), nombre: "Torta de bistec", precioCentavos: 6500))
    container.mainContext.insert(PlatilloLocal(id: UUID(), productoId: producto.id, carneId: UUID(), nombre: "Torta de pastor", precioCentavos: 6000))

    return NavigationStack {
        ProductoDetailView(producto: producto, vm: MenuViewModel())
    }
    .modelContainer(container)
}
