import SwiftUI

struct MenuRowView: View {
    let nombre: String
    let activo: Bool

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "fork.knife")
                .font(.title3)
                .foregroundStyle(.blanco)
                .frame(width: 44, height: 44)
                .background(activo ? Color.naranjaTaco : Color.carbon.opacity(0.6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .accessibilityHidden(true)
            Text(nombre)
                .font(.headline)
                .foregroundStyle(.carbon)
            Spacer()
            if !activo {
                Text("No disponible")
                    .font(.subheadline)
                    .foregroundStyle(Color.carbon.opacity(0.6))
            }
        }
        .padding(.vertical, 6)
    }
}

#Preview {
    List {
        MenuRowView(nombre: "Pastor", activo: true)
        MenuRowView(nombre: "Suadero", activo: false)
    }
}
