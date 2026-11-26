import SwiftUI

struct OrderCardView: View {
    let cliente: String?
    let estado: String
    let totalCentavos: Int
    let creado: Date
    let numeroArticulos: Int

    private var entregado: Bool {
        estado == EstadoPedido.delivered.rawValue
    }

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(cliente ?? "Sin nombre")
                    .font(.headline)
                    .foregroundStyle(.carbon)
                Text("\(numeroArticulos) \(numeroArticulos == 1 ? "artículo" : "artículos") · \(creado.comoFecha)")
                    .font(.caption)
                    .foregroundStyle(Color.carbon.opacity(0.6))
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                Text(totalCentavos.comoPesos)
                    .font(.headline)
                    .foregroundStyle(.verdeTaco)
                Label(EstadoPedido(rawValue: estado)?.titulo ?? estado, systemImage: entregado ? "checkmark.circle.fill" : "clock.fill")
                    .font(.caption.bold())
                    .foregroundStyle(entregado ? Color.blanco : Color.carbon)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(entregado ? Color.verdeTaco : Color.naranjaTaco)
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 6)
    }
}

#Preview {
    List {
        OrderCardView(cliente: "Mesa 3", estado: "pending", totalCentavos: 5800, creado: Date(), numeroArticulos: 2)
        OrderCardView(cliente: nil, estado: "delivered", totalCentavos: 1800, creado: Date(), numeroArticulos: 1)
    }
}
