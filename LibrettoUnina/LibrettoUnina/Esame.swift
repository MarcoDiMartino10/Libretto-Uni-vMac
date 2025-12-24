import Foundation

struct Esame: Identifiable, Codable {
    var id = UUID()
    var nome: String
    var voto: Int
    var cfu: Int
    var conLode: Bool
    var data: Date
    var professore: String?
    
    var faMedia: Bool
}
