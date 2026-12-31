private func sheet(_ seed: UInt32, _ terms: Int) -> String {
    var dice = Dice(seed), text = "", depth = 0
    for i in 0..<terms {
        if i > 0 {
            text += [" + ", " - ", " * ", " + "][Int(dice.roll() >> 28 & 3)]
        }
        if dice.roll() >> 30 == 0, depth < 8 {
            text += "("
            depth += 1
        }
        let value = dice.roll()
        text += value >> 28 == 0 ? "x" : String(value >> 8 & 65535)
        if dice.roll() >> 30 == 0, depth > 0 {
            text += ")"
            depth -= 1
        }
    }
    return text + String(repeating: ")", count: depth)
}

private struct Parser {
    let text: [UInt8]
    let x: UInt32
    var at = 0

    /// Skips blanks and returns the next character, or nothing at the end.
    mutating func peek() -> UInt8? {
        while at < text.count, text[at] == UInt8(ascii: " ") {
            at += 1
        }
        return at < text.count ? text[at] : nil
    }

    mutating func factor() -> UInt32 {
        switch peek() {
        case UInt8(ascii: "x"):
            at += 1
            return x
        case UInt8(ascii: "("):
            at += 1
            let value = expression()
            _ = peek()
            at += 1
            return value
        default:
            var value: UInt32 = 0
            while at < text.count, case UInt8(ascii: "0")...UInt8(ascii: "9") = text[at] {
                value = value &* 10 &+ UInt32(text[at] - UInt8(ascii: "0"))
                at += 1
            }
            return value
        }
    }

    mutating func term() -> UInt32 {
        var value = factor()
        while peek() == UInt8(ascii: "*") {
            at += 1
            value &*= factor()
        }
        return value
    }

    mutating func expression() -> UInt32 {
        var value = term()
        while true {
            switch peek() {
            case UInt8(ascii: "+"):
                at += 1
                value &+= term()
            case UInt8(ascii: "-"):
                at += 1
                value &-= term()
            default:
                return value
            }
        }
    }
}

func parse(_ seed: UInt32, _ terms: Int, _ rounds: Int) -> UInt32 {
    let text = Array(sheet(seed, terms).utf8)
    var total: UInt32 = 0
    for r in 0..<UInt32(rounds) {
        var parser = Parser(text: text, x: seed &+ r)
        total = total &* 33 &+ parser.expression()
    }
    return total
}
