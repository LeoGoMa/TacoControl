import SwiftUI

struct ProductRowView: View {
    let nombre: String
    let precioCentavos: Int

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "fork.knife")
                .font(.title3)
                .foregroundStyle(.blanco)
                .frame(width: 44, height: 44)
                .background(.naranjaTaco)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .shadow(color: .carbon.opacity(0.15), radius: 3, y: 2)
                .accessibilityHidden(true)
            Text(nombre)
                .font(.headline)
                .foregroundStyle(.carbon)
            Spacer()
            Text(precioCentavos.comoPesos)
                .font(.headline)
                .foregroundStyle(.verdeTaco)
        }
        .padding(.vertical, 6)
    }
}

#Preview {
    List {
        ProductRowView(nombre: "Pastor", precioCentavos: 1800)
        ProductRowView(nombre: "Suadero", precioCentavos: 2000)
    }
}
