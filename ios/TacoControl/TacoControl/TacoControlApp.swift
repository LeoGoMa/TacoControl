import SwiftUI
import SwiftData

@main
struct TacoControlApp: App {
    var body: some Scene {
        WindowGroup {
            HomeView()
        }
        .modelContainer(for: [ProductoLocal.self, PedidoLocal.self])
    }
}
