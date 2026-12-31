import Foundation

func dates(_ seed: UInt32, _ n: Int) throws -> UInt32 {
    var dice = Dice(seed)
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = .gmt
    let style = Date.ISO8601FormatStyle().year().month().day()
    var total: UInt32 = 0
    for _ in 0..<n {
        let date = Date(timeIntervalSince1970: Double(dice.roll() % 40000) * 86400)
        let text = date.formatted(style)
        guard try Date(text, strategy: style) == date else { return 0 }
        let weekday = (calendar.component(.weekday, from: date) + 5) % 7 + 1  // Foundation starts with Sunday
        total = fold(total, fnv("\(text) \(weekday)".utf8))
    }
    return total
}
