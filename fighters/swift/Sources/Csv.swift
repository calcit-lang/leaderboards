import Foundation
import SwiftCSV

private let cities = ["cairo", "lima", "oslo", "tokyo"]

private func quoted(_ field: String) -> String {
    field.contains { ",\"\n".contains($0) } ? "\"\(field.replacing("\"", with: "\"\""))\"" : field
}

private func table(_ dice: inout Dice, _ n: Int) -> String {
    var out = "city,note,amount\n"
    for _ in 0..<n {
        let city = cities[Int(dice.roll() >> 30)], more = dice.roll() >> 31 == 1
        var note = dice.word()
        if more {
            note += ", \"\(dice.word())\""
        }
        out += "\(city),\(quoted(note)),\(dice.roll() >> 20)\n"
    }
    return out
}

func csv(_ seed: UInt32, _ n: Int) throws -> UInt32 {
    var dice = Dice(seed)
    var sums: [String: UInt32] = [:]
    for row in try NamedCSV(string: table(&dice, n), delimiter: .comma).rows {
        sums[row["city"]!, default: 0] += UInt32(row["amount"]!)! + UInt32(row["note"]!.count)
    }
    return cities.reduce(0) { fold($0, sums[$1] ?? 0) }
}
