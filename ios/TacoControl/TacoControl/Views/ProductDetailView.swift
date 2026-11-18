import SwiftUI
import SwiftData

struct ProductDetailView: View {
    let producto: ProductoLocal

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "fork.knife.circle.fill")
                .font(.system(size: 90))
                .foregroundStyle(.naranjaTaco)
                .accessibilityHidden(true)
            Text(producto.nombre)
                .font(.largeTitle.bold())
                .foregroundStyle(.carbon)
            Text(producto.precioCentavos.comoPesos)
                .font(.system(size: 44, weight: .bold))
                .foregroundStyle(.verdeTaco)
            Label("Disponible", systemImage: "checkmark.circle.fill")
                .font(.headline)
                .foregroundStyle(.blanco)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(.verdeTaco)
                .clipShape(Capsule())
        }
        .frame(maxWidth: .infinity)
        .padding(30)
        .background(.blanco)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .carbon.opacity(0.1), radius: 8, y: 4)
        .padding()
        .frame(maxHeight: .infinity, alignment: .top)
        .background(.crema, ignoresSafeAreaEdges: .bottom)
    }
}

#Preview {
    // SwiftData necesita un contenedor antes de crear el producto
    let container = try! ModelContainer(for: ProductoLocal.self, PedidoLocal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let producto = ProductoLocal(id: UUID(), nombre: "Pastor", precioCentavos: 1800, activo: true)

    return NavigationStack {
        ProductDetailView(producto: producto)
    }
    .modelContainer(container)
}
