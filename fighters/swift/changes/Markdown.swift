private func phrase(_ dice: inout Dice) -> String {
    let parts = (0..<3 + dice.roll() >> 29).map { _ in
        switch dice.roll() >> 28 {
        case 0: "**\(dice.word())**"
        case 1: "`\(dice.word())`"
        case 2: "<"
        case 3: "&"
        default: dice.word()
        }
    }
    return parts.joined(separator: " ")
}

private func document(_ dice: inout Dice, _ blocks: Int) -> String {
    let lines = (0..<blocks).map { _ in
        switch dice.roll() >> 29 {
        case 0: String(repeating: "#", count: 1 + Int(dice.roll() >> 30) % 3) + " " + phrase(&dice)
        case 1...3: "- " + phrase(&dice)
        case 4: ""
        case 5: "| " + (0..<2 + dice.roll() >> 31).map { _ in phrase(&dice) }.joined(separator: " | ") + " |"
        default: phrase(&dice)
        }
    }
    return lines.joined(separator: "\n")
}

private func inline(_ text: Substring) -> String {
    var rest = text, out = "", bold = false, code = false
    while let c = rest.popFirst() {
        switch c {
        case "*" where rest.first == "*":
            rest.removeFirst()
            bold.toggle()
            out += bold ? "<b>" : "</b>"
        case "`":
            code.toggle()
            out += code ? "<code>" : "</code>"
        case "<": out += "&lt;"
        case "&": out += "&amp;"
        default: out.append(c)
        }
    }
    return out
}

private func render(_ text: String) -> String {
    var out = "", inside: String?
    for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
        let around = line.hasPrefix("- ") ? "ul" : line.hasPrefix("| ") ? "table" : nil
        if around != inside {
            if let inside {
                out += "</\(inside)>\n"
            }
            if let around {
                out += "<\(around)>\n"
            }
            inside = around
        }
        if around == "table" {
            let cells = line.dropFirst(2).dropLast(2).split(separator: " | ").map { "<td>\(inline($0))</td>" }
            out += "<tr>\(cells.joined())</tr>\n"
        } else if around == "ul" {
            out += "<li>\(inline(line.dropFirst(2)))</li>\n"
        } else if line.hasPrefix("#") {
            let level = line.prefix { $0 == "#" }.count
            out += "<h\(level)>\(inline(line.dropFirst(level + 1)))</h\(level)>\n"
        } else if !line.isEmpty {
            out += "<p>\(inline(line))</p>\n"
        }
    }
    if let inside {
        out += "</\(inside)>\n"
    }
    return out
}

func markdown(_ seed: UInt32, _ blocks: Int) -> UInt32 {
    var dice = Dice(seed)
    return fnv(render(document(&dice, blocks)).utf8)
}
