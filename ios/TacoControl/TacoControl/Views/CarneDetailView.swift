import SwiftUI
import SwiftData

struct CarneDetailView: View {
    let carne: CarneLocal
    @ObservedObject var vm: MenuViewModel
    @Environment(\.modelContext) private var context
    @Query(sort: \PlatilloLocal.nombre) private var platillos: [PlatilloLocal]
    @State private var elegido: Bool?

    // Mientras se guarda muestra lo elegido; al terminar vuelve a lo guardado, así que si el PATCH falla regresa solo
    private var disponible: Binding<Bool> {
        Binding(
            get: { elegido ?? carne.activa },
            set: { nuevo in
                elegido = nuevo
                Task {
                    _ = await vm.cambiarCarne(carne, activa: nuevo, context: context)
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
                ForEach(platillos.filter { $0.carneId == carne.id }) { platillo in
                    ProductRowView(nombre: platillo.nombre, precioCentavos: platillo.precioCentavos)
                }
            }
            .listRowBackground(Color.blanco)
        }
        .scrollContentBackground(.hidden)
        .background(.crema)
        .navigationTitle(carne.nombre)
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
    // SwiftData necesita un contenedor antes de crear la carne
    let container = try! ModelContainer(for: CarneLocal.self, ProductoLocal.self, PlatilloLocal.self, PedidoLocal.self, ArticuloLocal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let carne = CarneLocal(id: UUID(), nombre: "Pastor", activa: true)
    container.mainContext.insert(carne)
    container.mainContext.insert(PlatilloLocal(id: UUID(), productoId: UUID(), carneId: carne.id, nombre: "Taco de pastor", precioCentavos: 1800))
    container.mainContext.insert(PlatilloLocal(id: UUID(), productoId: UUID(), carneId: carne.id, nombre: "Torta de pastor", precioCentavos: 6000))

    return NavigationStack {
        CarneDetailView(carne: carne, vm: MenuViewModel())
    }
    .modelContainer(container)
}
