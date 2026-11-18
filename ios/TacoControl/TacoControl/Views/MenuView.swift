import SwiftUI
import SwiftData

struct MenuView: View {
    @StateObject private var vm = MenuViewModel()
    @Environment(\.modelContext) private var context
    @Query(filter: #Predicate<ProductoLocal> { $0.activo == true }, sort: \ProductoLocal.nombre)
    private var productos: [ProductoLocal]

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
                    Text(mensaje)
                        .font(.callout)
                        .foregroundStyle(.red)
                        .padding([.horizontal, .top])
                }

                List(productos) { producto in
                    NavigationLink {
                        ProductDetailView(producto: producto)
                    } label: {
                        ProductRowView(nombre: producto.nombre, precioCentavos: producto.precioCentavos)
                    }
                    .listRowBackground(Color.blanco)
                }
                .scrollContentBackground(.hidden)
                .overlay {
                    if vm.cargando && productos.isEmpty {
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
        .modelContainer(for: [ProductoLocal.self, PedidoLocal.self], inMemory: true)
}
