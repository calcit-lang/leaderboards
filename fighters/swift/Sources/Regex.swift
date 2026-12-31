private func letter(_ dice: inout Dice, _ n: Int) -> String {
    let pieces = (0..<n).map { _ in
        let kind = dice.roll() >> 30
        var piece = dice.word()
        if kind == 0 || kind == 2 {
            piece += String(dice.roll() >> 20 & 255)
        }
        if kind < 3 {
            piece += "@" + dice.word() + "."
            piece += kind == 2 ? "xyz" : ["com", "org", "net"][Int(dice.roll() % 3)]
        }
        return piece
    }
    return pieces.joined(separator: " ")
}

func regex(_ seed: UInt32, _ n: Int) -> UInt32 {
    var dice = Dice(seed)
    let text = letter(&dice, n)
    return text.matches(of: /[a-z]+[0-9]+@[a-z]+\.(?:com|org|net)/).reduce(0) { total, match in
        fold(total, UInt32(text.utf8.distance(from: text.startIndex, to: match.range.upperBound)))
    }
}
