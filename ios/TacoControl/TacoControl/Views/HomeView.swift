import SwiftUI
import SwiftData

struct HomeView: View {
    var body: some View {
        TabView {
            MenuView()
                .tabItem {
                    Label("Menú", systemImage: "fork.knife")
                }
            OrdersView()
                .tabItem {
                    Label("Pedidos", systemImage: "list.clipboard")
                }
            SalesView()
                .tabItem {
                    Label("Ventas", systemImage: "chart.bar.fill")
                }
        }
        .tint(.verdeTaco)
        // Los colores son fijos: en modo oscuro el texto del sistema quedaría blanco sobre las filas blancas
        .preferredColorScheme(.light)
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [CarneLocal.self, ProductoLocal.self, PlatilloLocal.self, PedidoLocal.self, ArticuloLocal.self], inMemory: true)
}
