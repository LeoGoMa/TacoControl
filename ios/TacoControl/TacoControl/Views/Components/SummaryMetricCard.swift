import SwiftUI

struct SummaryMetricCard: View {
    let titulo: String
    let valor: String
    let icono: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icono)
                .font(.largeTitle)
                .foregroundStyle(.naranjaTaco)
                .accessibilityHidden(true)
            Text(titulo)
                .font(.headline)
                .foregroundStyle(Color.carbon.opacity(0.6))
            Text(valor)
                .font(.system(size: 44, weight: .bold))
                .foregroundStyle(.verdeTaco)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }
        .frame(maxWidth: .infinity)
        .padding(30)
        .background(.blanco)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .carbon.opacity(0.1), radius: 8, y: 4)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(spacing: 16) {
        SummaryMetricCard(titulo: "Pedidos entregados hoy", valor: "3", icono: "checkmark.seal.fill")
        SummaryMetricCard(titulo: "Total vendido hoy", valor: 12000.comoPesos, icono: "dollarsign.circle.fill")
    }
    .padding()
    .background(.crema)
}
