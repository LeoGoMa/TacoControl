import SwiftUI
import SwiftData

struct MenuView: View {
    @StateObject private var vm = MenuViewModel()
    @Environment(\.modelContext) private var context
    @Query(sort: \CarneLocal.nombre) private var carnes: [CarneLocal]
    @Query(sort: \ProductoLocal.nombre) private var productos: [ProductoLocal]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ZStack {
                    Color.verdeTaco
                    HStack(spacing: 12) {
                        Image(systemName: "fork.knife")
                            .font(.title)
                            .accessibilityHidden(true)
                        Text("TacoControl")
                            .font(.largeTitle.bold())
                    }
                    .foregroundStyle(.blanco)
                    .padding(.vertical, 24)
                }
                .fixedSize(horizontal: false, vertical: true)

                if vm.sinConexion {
                    AvisoSinConexion()
                }

                if let mensaje = vm.mensajeError {
                    MensajeError(texto: mensaje)
                        .padding([.horizontal, .top])
                }

                List {
                    Section("Carnes") {
                        ForEach(carnes) { carne in
                            NavigationLink {
                                CarneDetailView(carne: carne, vm: vm)
                            } label: {
                                MenuRowView(nombre: carne.nombre, activo: carne.activa)
                            }
                        }
                    }
                    .listRowBackground(Color.blanco)

                    Section("Productos") {
                        ForEach(productos) { producto in
                            NavigationLink {
                                ProductoDetailView(producto: producto, vm: vm)
                            } label: {
                                MenuRowView(nombre: producto.nombre, activo: producto.activo)
                            }
                        }
                    }
                    .listRowBackground(Color.blanco)
                }
                .scrollContentBackground(.hidden)
                .overlay {
                    if vm.cargando && carnes.isEmpty && productos.isEmpty {
                        ProgressView()
                    }
                }
                .refreshable {
                    await vm.cargar(context: context)
                }
            }
            .background(.crema, ignoresSafeAreaEdges: .bottom)
            .navigationTitle("Menú")
            .navigationBarTitleDisplayMode(.inline)
        }
        .task {
            await vm.cargar(context: context)
        }
    }
}

#Preview {
    MenuView()
        .modelContainer(for: [CarneLocal.self, ProductoLocal.self, PlatilloLocal.self, PedidoLocal.self, ArticuloLocal.self], inMemory: true)
}
