import SwiftUI

struct SalesView: View {
    @StateObject private var vm = VentasViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    ZStack {
                        Color.naranjaTaco
                        VStack(spacing: 8) {
                            HStack(spacing: 12) {
                                Image(systemName: "chart.bar.fill")
                                    .font(.title)
                                    .accessibilityHidden(true)
                                Text("Ventas de hoy")
                                    .font(.largeTitle.bold())
                            }
                            if let ventas = vm.ventas {
                                Text(ventas.date)
                                    .font(.headline)
                            }
                        }
                        .foregroundStyle(.carbon)
                        .padding(.vertical, 24)
                    }
                    .fixedSize(horizontal: false, vertical: true)

                    if vm.sinConexion {
                        AvisoSinConexion()
                    }

                    if let mensaje = vm.mensajeError {
                        Text(mensaje)
                            .font(.callout)
                            .foregroundStyle(.red)
                            .padding([.horizontal, .top])
                    }

                    if let ventas = vm.ventas {
                        VStack(spacing: 16) {
                            SummaryMetricCard(titulo: "Pedidos entregados hoy", valor: "\(ventas.deliveredOrders)", icono: "checkmark.seal.fill")
                            SummaryMetricCard(titulo: "Total vendido hoy", valor: ventas.totalCents.comoPesos, icono: "dollarsign.circle.fill")
                        }
                        .padding()
                    } else if vm.cargando {
                        ProgressView()
                            .padding(.top, 40)
                    }
                }
            }
            .refreshable {
                await vm.cargar()
            }
            .background(.crema, ignoresSafeAreaEdges: .bottom)
            .navigationTitle("Ventas")
            .navigationBarTitleDisplayMode(.inline)
        }
        .task {
            await vm.cargar()
        }
    }
}

#Preview {
    SalesView()
}
