import SwiftUI

struct PredictionView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    
    let currentExams: [Esame]
    @State private var cfuEsameFuturo = 6
    @State private var votoEsameFuturo = 24
    @State private var faMediaEsameFuturo = true
    
    private var accentColor: Color {
        Color.blue
    }
    
    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                Text("Previsione Media")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(accentColor)
                
                Text("Simula l'impatto di un nuovo esame sulla tua media")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 20)
            .padding(.bottom, 10)
            
            ScrollView {
                VStack(spacing: 20) {
                    GroupBox(label:
                        Label("Esame Ipotetico", systemImage: "plus.circle.fill")
                            .foregroundColor(accentColor)
                    ) {
                        VStack(spacing: 15) {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("CFU:")
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    Text("\(cfuEsameFuturo)")
                                        .fontWeight(.semibold)
                                        .foregroundColor(accentColor)
                                }
                                
                                Slider(value: Binding(
                                    get: { Double(cfuEsameFuturo) },
                                    set: { cfuEsameFuturo = Int($0) }
                                ), in: 3...10, step: 1)
                                .accentColor(accentColor)
                            }
                            .padding(.top, 5)
                            
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("Voto:")
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    Text("\(votoEsameFuturo)")
                                        .fontWeight(.semibold)
                                        .foregroundColor(accentColor)
                                }
                                
                                Slider(value: Binding(
                                    get: { Double(votoEsameFuturo) },
                                    set: { votoEsameFuturo = Int($0) }
                                ), in: 18...30, step: 1)
                                .accentColor(accentColor)
                            }
                            
                            Toggle(isOn: $faMediaEsameFuturo) {
                                Text("Includi nella media")
                                    .foregroundColor(.secondary)
                            }
                            .toggleStyle(SwitchToggleStyle(tint: accentColor))
                        }
                        .padding(5)
                    }
                    .padding(.horizontal)
                    
                    GroupBox(label:
                        Label("Risultati", systemImage: "chart.bar.fill")
                            .foregroundColor(accentColor)
                    ) {
                        VStack(spacing: 15) {
                            let esamiPerMedia = currentExams.filter { $0.faMedia }
                            let totaleCFUAttuali = esamiPerMedia.map { $0.cfu }.reduce(0, +)
                            let sommaVotiPesati = esamiPerMedia.map {
                                Double($0.conLode ? 30 : $0.voto) * Double($0.cfu)
                            }.reduce(0, +)
                            
                            let mediaAttuale = totaleCFUAttuali > 0 ? sommaVotiPesati / Double(totaleCFUAttuali) : 0
                            let nuoviCFUTotali = faMediaEsameFuturo ?
                                totaleCFUAttuali + cfuEsameFuturo : totaleCFUAttuali
                            let nuovaSommaPesata = faMediaEsameFuturo ?
                                sommaVotiPesati + (Double(votoEsameFuturo) * Double(cfuEsameFuturo)) : sommaVotiPesati
                            
                            let nuovaMedia = nuoviCFUTotali > 0 ? nuovaSommaPesata / Double(nuoviCFUTotali) : 0
                            let votoLaurea = nuovaMedia * 110 / 30
                            
                            VStack(spacing: 12) {
                                MacResultRow(
                                    title: "Media Attuale",
                                    value: String(format: "%.2f", mediaAttuale),
                                    icon: "book.fill",
                                    color: .gray
                                )
                                
                                MacResultRow(
                                    title: "Nuova Media",
                                    value: String(format: "%.2f", nuovaMedia),
                                    icon: "star.fill",
                                    color: accentColor
                                )
                                
                                MacResultRow(
                                    title: "Voto Laurea Stimato",
                                    value: String(format: "%.2f", votoLaurea),
                                    icon: "graduationcap.fill",
                                    color: Color.green
                                )
                            }
                            .padding(5)
                            
                            Divider()
                                .padding(.vertical, 5)
                            
                            VStack(alignment: .leading, spacing: 5) {
                                Text("Dettagli")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                HStack {
                                    Text("Esami nella media: \(esamiPerMedia.count)/\(currentExams.count)")
                                    Spacer()
                                    Text("CFU: \(faMediaEsameFuturo ? nuoviCFUTotali : totaleCFUAttuali)")
                                }
                                .font(.caption)
                                .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            
            Button(action: {
                dismiss()
            }) {
                Text("Chiudi")
                    .fontWeight(.medium)
                    .padding(8)
                    .frame(width: 120)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding(.vertical)
        }
        .frame(minWidth: 450, minHeight: 500)
        .padding()
    }
}

struct MacResultRow: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(color)
                .frame(width: 28, height: 28)
                .background(color.opacity(0.1))
                .cornerRadius(6)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            
            Spacer()
        }
    }
}
