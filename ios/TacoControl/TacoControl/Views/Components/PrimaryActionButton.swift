import SwiftUI

struct PrimaryActionButton: View {
    let titulo: String
    let icono: String
    let cargando: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                if cargando {
                    ProgressView()
                        .tint(.blanco)
                } else {
                    Image(systemName: icono)
                    Text(titulo)
                        .bold()
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .tint(.verdeTaco)
        .disabled(cargando)
    }
}

#Preview {
    VStack(spacing: 16) {
        PrimaryActionButton(titulo: "Guardar pedido", icono: "tray.and.arrow.down", cargando: false) {}
        PrimaryActionButton(titulo: "Guardar pedido", icono: "tray.and.arrow.down", cargando: true) {}
    }
    .padding()
}
