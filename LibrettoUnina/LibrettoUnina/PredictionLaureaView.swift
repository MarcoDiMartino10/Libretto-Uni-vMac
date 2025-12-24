import SwiftUI

struct PredictionLaureaView: View {
    @Environment(\.dismiss) var dismiss
    let votoBaseLaurea: Double
    
    enum StatoStudente: String, CaseIterable, Identifiable {
        case inCorso = "In corso"
        case fuoriCorso1 = "1 Anno Fuori Corso"
        case fuoriCorsoAltro = "Oltre 1 Anno"
        var id: String { self.rawValue }
    }
    
    @State private var statoStudente: StatoStudente = .inCorso
    @State private var puntiSeduta: Int = 3

    var bonusMedia: Double {
        if votoBaseLaurea > 77 {
            return (votoBaseLaurea * 3 / 22) - 11
        }
        return 0
    }
    
    var bonusStato: Int {
        switch statoStudente {
        case .inCorso:
            return 5
        case .fuoriCorso1:
            return 2
        case .fuoriCorsoAltro:
            return 0
        }
    }
    
    var votoFinale: (voto: Int, lode: Bool) {
        let punteggioTotale = votoBaseLaurea + bonusMedia + Double(bonusStato) + Double(puntiSeduta)
        
        if punteggioTotale >= 111 { 
            return (110, true)
        }
        
        let votoArrotondato = Int(round(punteggioTotale))
        
        if votoArrotondato > 110 {
            return (110, false)
        }
        
        return (votoArrotondato, false)
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("Previsione Voto di Laurea")
                .font(.largeTitle)
                .padding(.top)
            
            Form {
                Section(header: Text("Punteggio di Partenza")) {
                    StatView(label: "Voto Base (in 110)", value: String(format: "%.2f", votoBaseLaurea))
                    StatView(label: "Bonus per Media > 77", value: String(format: "+ %.2f", bonusMedia))
                }
                
                Section(header: Text("Bonus Aggiuntivi")) {
                    Picker("Stato Studente", selection: $statoStudente) {
                        ForEach(StatoStudente.allCases) { stato in
                            Text(stato.rawValue).tag(stato)
                        }
                    }
                    .pickerStyle(.segmented)
                    
                    Text("Bonus: \(bonusStato) punti")
                    
                    Stepper("Punti Seduta di Laurea: \(puntiSeduta)", value: $puntiSeduta, in: 1...6)
                }
                
                Section(header: Text("Risultato Finale").font(.headline)) {
                    HStack {
                        Text("Voto di Laurea Previsto")
                            .font(.title2)
                        Spacer()
                        Text("\(votoFinale.voto)\(votoFinale.lode ? " e Lode" : "")")
                            .font(.title2.bold())
                            .foregroundColor(.accentColor)
                    }
                }
            }
            
            Button("Chiudi") {
                dismiss()
            }
            .padding()
            .keyboardShortcut(.cancelAction)
        }
        .padding()
        .frame(minWidth: 500, minHeight: 450)
    }
}
