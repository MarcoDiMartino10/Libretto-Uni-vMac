import Foundation
import Combine
import SwiftUI

class LibrettoViewModel: ObservableObject {
    @Published var esami: [Esame] = [] {
        didSet {
            salvaEsami()
        }
    }
    
    private let saveKey = "EsamiSalvati"

    init() {
    }
    
    func aggiungiEsame(nome: String, voto: Int, cfu: Int, conLode: Bool, data: Date, professore: String?, faMedia: Bool) {
        let nuovoEsame = Esame(
            nome: nome,
            voto: voto,
            cfu: cfu,
            conLode: conLode,
            data: data,
            professore: professore,
            faMedia: faMedia
        )
        esami.append(nuovoEsame)
    }
    
    func aggiornaEsame(id: UUID, nome: String, voto: Int, cfu: Int, conLode: Bool, data: Date, professore: String?, faMedia: Bool) {
        if let index = esami.firstIndex(where: { $0.id == id }) {
            esami[index].nome = nome
            esami[index].voto = voto
            esami[index].cfu = cfu
            esami[index].conLode = conLode
            esami[index].data = data
            esami[index].professore = professore
            esami[index].faMedia = faMedia
        }
    }
    
    func rimuoviEsame(at offsets: IndexSet) {
        esami.remove(atOffsets: offsets)
    }
    
    func muoviEsame(from source: IndexSet, to destination: Int) {
        esami.move(fromOffsets: source, toOffset: destination)
    }


    var cfuTotaliAcquisiti: Int {
        esami.reduce(0) { $0 + $1.cfu }
    }
    
    var cfuValidiPerMedia: Int {
        esami.filter { $0.faMedia }.reduce(0) { $0 + $1.cfu }
    }
    
    var mediaPonderata: Double {
        let esamiValidi = esami.filter { $0.faMedia }
        let cfuValidi = cfuValidiPerMedia
        
        guard cfuValidi > 0 else { return 0.0 }
        
        let sommaPonderata = esamiValidi.reduce(0.0) { totale, esame in
            let votoPonderato = esame.conLode ? 30 : esame.voto
            return totale + (Double(votoPonderato) * Double(esame.cfu))
        }
        
        return sommaPonderata / Double(cfuValidi)
    }
    
    var votoBaseLaurea: Double {
        guard mediaPonderata > 0 else { return 0.0 }
        return (mediaPonderata / 30.0) * 110.0
    }
    
    
    private func salvaEsami() {
        if let datiCodificati = try? JSONEncoder().encode(esami) {
            UserDefaults.standard.set(datiCodificati, forKey: saveKey)
        }
    }
    
    func caricaEsami() {
        if let datiSalvati = UserDefaults.standard.data(forKey: saveKey) {
            if let esamiDecodificati = try? JSONDecoder().decode([Esame].self, from: datiSalvati) {
                self.esami = esamiDecodificati
            }
        }
    }
}
