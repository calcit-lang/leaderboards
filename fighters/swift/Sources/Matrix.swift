private func grid(_ dice: inout Dice, _ n: Int) -> [[Double]] {
    (0..<n).map { _ in (0..<n).map { _ in Double((dice.roll() >> 8) % 1000) } }
}

func matrix(_ seed: UInt32, _ n: Int) -> UInt32 {
    var dice = Dice(seed)
    let a = grid(&dice, n), b = grid(&dice, n)
    let columns = b.indices.map { x in b.map { $0[x] } }
    var total: UInt32 = 0
    for row in a {
        for column in columns {
            let cell = zip(row, column).reduce(0) { $0 + $1.0 * $1.1 }
            total = fold(total, UInt32(cell))
        }
    }
    return total
}
