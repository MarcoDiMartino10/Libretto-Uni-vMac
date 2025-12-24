import SwiftUI

struct AddExamView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: LibrettoViewModel
    
    @State private var nome = ""
    @State private var voto = 18
    @State private var cfu = 6
    @State private var conLode = false
    @State private var data = Date()
    @State private var professore = ""
    @State private var faMedia = true

    private var votoRange: ClosedRange<Int> {
        return faMedia ? 18...30 : 0...30
    }

    var body: some View {
        VStack {
            Text("Aggiungi Nuovo Esame")
                .font(.largeTitle)
                .padding()

            Form {
                TextField("Nome Esame", text: $nome)
                
                Stepper("Voto: \(voto)", value: $voto, in: votoRange)
                
                if voto == 30 {
                    Toggle("30 e Lode", isOn: $conLode)
                }
                
                Stepper("CFU: \(cfu)", value: $cfu, in: 1...30)
                DatePicker("Data", selection: $data, displayedComponents: .date)
                TextField("Professore (opzionale)", text: $professore)
                
                Toggle("Valido per la media", isOn: $faMedia)
            }

            HStack {
                Button("Annulla") { dismiss() }
                .keyboardShortcut(.cancelAction)

                Button("Salva") {
                    viewModel.aggiungiEsame(
                        nome: nome, voto: voto, cfu: cfu, conLode: conLode, data: data,
                        professore: professore.isEmpty ? nil : professore,
                        faMedia: faMedia
                    )
                    dismiss()
                }
                .disabled(nome.isEmpty)
                .keyboardShortcut(.defaultAction)
            }
            .padding()
        }
        .padding()
        .frame(minWidth: 400, minHeight: 450)
        .onChange(of: voto) {
            if voto < 30 { conLode = false }
        }
        .onChange(of: faMedia) {
            if faMedia && voto < 18 {
                voto = 18
            }
        }
    }
}
