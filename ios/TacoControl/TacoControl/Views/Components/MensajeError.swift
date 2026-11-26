import SwiftUI

struct MensajeError: View {
    let texto: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.naranjaTaco)
                .accessibilityHidden(true)
            Text(texto)
                .foregroundStyle(.carbon)
        }
        .font(.callout)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    MensajeError(texto: "Sin conexión: no se pudo guardar. Intenta de nuevo.")
        .padding()
}
