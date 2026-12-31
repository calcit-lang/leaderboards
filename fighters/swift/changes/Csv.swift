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
        let amount = dice.roll() >> 20
        out += "\(city),\(quoted(note)),\(dice.roll() >> 29 == 0 ? "n/a" : String(amount))\n"
    }
    return out
}

func csv(_ seed: UInt32, _ n: Int) throws -> UInt32 {
    var dice = Dice(seed)
    var sums: [String: UInt32] = [:], bad: [UInt32] = []
    for (i, row) in try NamedCSV(string: table(&dice, n), delimiter: .comma).rows.enumerated() {
        guard let amount = UInt32(row["amount"]!) else {
            bad.append(UInt32(i + 1))
            continue
        }
        sums[row["city"]!, default: 0] += amount + UInt32(row["note"]!.count)
    }
    return (cities.map { sums[$0] ?? 0 } + bad).reduce(0, fold)
}
