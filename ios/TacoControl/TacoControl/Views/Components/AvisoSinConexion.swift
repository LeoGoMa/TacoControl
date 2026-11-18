import SwiftUI

struct AvisoSinConexion: View {
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "wifi.slash")
                .font(.title3)
                .accessibilityHidden(true)
            Text("Sin conexión: datos guardados, pueden estar desactualizados")
                .font(.subheadline.bold())
        }
        .foregroundStyle(.carbon)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.naranjaTaco)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .carbon.opacity(0.15), radius: 4, y: 2)
        .padding([.horizontal, .top])
    }
}

#Preview {
    AvisoSinConexion()
}
