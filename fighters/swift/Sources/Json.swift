import Foundation

private struct Person: Codable {
    let id: UInt32
    let name: String
    let score: UInt32
    let good: Bool
    let tags: [String]

    init(id: UInt32, dice: inout Dice) {
        self.id = id
        name = dice.word()
        score = dice.roll() >> 12
        good = dice.roll() >> 31 == 1
        tags = (0..<dice.roll() >> 30).map { _ in dice.word() }
    }
}

func json(_ seed: UInt32, _ n: Int) throws -> UInt32 {
    var dice = Dice(seed)
    let text = try JSONEncoder().encode((0..<UInt32(n)).map { Person(id: $0, dice: &dice) })
    return try JSONDecoder().decode([Person].self, from: text).reduce(0) { total, person in
        fold(total, person.id + UInt32(person.name.count + person.tags.count)) &+ (person.good ? person.score : 0)
    }
}
