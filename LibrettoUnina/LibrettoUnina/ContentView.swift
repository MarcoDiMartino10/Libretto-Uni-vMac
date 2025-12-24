import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = LibrettoViewModel()
    
    @State private var showingAddExamSheet = false
    @State private var showingPredictionSheet = false
    @State private var showingLaureaSheet = false
    @State private var esameDaModificare: Esame?

    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Statistiche")) {
                    StatView(label: "Media Ponderata", value: String(format: "%.2f", viewModel.mediaPonderata))
                    StatView(label: "Voto Laurea (base)", value: String(format: "%.2f", viewModel.votoBaseLaurea))
                    StatView(label: "CFU Validi per Media", value: "\(viewModel.cfuValidiPerMedia)")
                    StatView(label: "CFU Totali Acquisiti", value: "\(viewModel.cfuTotaliAcquisiti)")
                    
                }
                
                Section(header: Text("Esami Sostenuti")) {
                    ForEach(viewModel.esami) { esame in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(esame.nome).font(.headline)
                                Text("Voto: \(esame.voto)\(esame.conLode ? " e Lode" : "") - CFU: \(esame.cfu)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            if !esame.faMedia {
                                Spacer()
                                Image(systemName: "asterisk.circle.fill")
                                    .foregroundColor(.accentColor)
                                    .help("Questo esame non è conteggiato nella media ponderata.")
                            }
                        }
                        .padding(.vertical, 4)
                        .contentShape(Rectangle())
                        .onTapGesture { self.esameDaModificare = esame }
                        .contextMenu {
                            Button(role: .destructive) {
                                if let index = viewModel.esami.firstIndex(where: { $0.id == esame.id }) {
                                    viewModel.rimuoviEsame(at: IndexSet(integer: index))
                                }
                            } label: { Label("Elimina Esame", systemImage: "trash") }
                        }
                    }
                    .onDelete { indexSet in viewModel.rimuoviEsame(at: indexSet) }
                    .onMove { source, destination in viewModel.muoviEsame(from: source, to: destination) }
                }
            }
            .listStyle(.inset)
            .frame(minWidth: 320)
            
            Text("Seleziona un esame per vedere i dettagli o aggiungine uno nuovo.")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .navigationTitle("Libretto Universitario")
        .toolbar {
            ToolbarItemGroup {
                Button(action: { showingLaureaSheet = true }) {
                    Label("Previsione Laurea", systemImage: "graduationcap.fill")
                }
                
                Button(action: { showingPredictionSheet = true }) {
                    Label("Previsione Media", systemImage: "wand.and.stars")
                }
                
                Button(action: { showingAddExamSheet = true }) {
                    Label("Aggiungi Esame", systemImage: "plus")
                }
            }
        }
        .sheet(item: $esameDaModificare) { esame in
            EditExamView(viewModel: viewModel, esame: esame)
        }
        .sheet(isPresented: $showingAddExamSheet) {
            AddExamView(viewModel: viewModel)
        }
        .sheet(isPresented: $showingPredictionSheet) {
            PredictionView(currentExams: viewModel.esami)
        }
        .sheet(isPresented: $showingLaureaSheet) {
            PredictionLaureaView(votoBaseLaurea: viewModel.votoBaseLaurea)
        }
        .onAppear {
            viewModel.caricaEsami()
        }
    }
}

struct StatView: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
            Spacer()
            Text(value).fontWeight(.bold)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
