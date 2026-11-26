import SwiftUI
import SwiftData

@main
struct TacoControlApp: App {
    var body: some Scene {
        WindowGroup {
            HomeView()
        }
        .modelContainer(for: [CarneLocal.self, ProductoLocal.self, PlatilloLocal.self, PedidoLocal.self, ArticuloLocal.self])
    }
}
