import SwiftUI

struct EditExamView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: LibrettoViewModel
    
    let esame: Esame
    
    @State private var nome: String
    @State private var voto: Int
    @State private var cfu: Int
    @State private var conLode: Bool
    @State private var data: Date
    @State private var professore: String
    @State private var faMedia: Bool

    private var votoRange: ClosedRange<Int> {
        return faMedia ? 18...30 : 0...30
    }

    init(viewModel: LibrettoViewModel, esame: Esame) {
        self.viewModel = viewModel
        self.esame = esame
        
        _nome = State(initialValue: esame.nome)
        _voto = State(initialValue: esame.voto)
        _cfu = State(initialValue: esame.cfu)
        _conLode = State(initialValue: esame.conLode)
        _data = State(initialValue: esame.data)
        _professore = State(initialValue: esame.professore ?? "")
        _faMedia = State(initialValue: esame.faMedia)
    }

    var body: some View {
        VStack {
            Text("Modifica Esame")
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

                Button("Salva Modifiche") {
                    viewModel.aggiornaEsame(
                        id: esame.id, nome: nome, voto: voto, cfu: cfu, conLode: conLode, data: data,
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
