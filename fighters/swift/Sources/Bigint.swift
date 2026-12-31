import BigInt

private func product(_ dice: inout Dice, _ n: Int) -> BigUInt {
    var value: BigUInt = 1
    for _ in 0..<n {
        value *= BigUInt(dice.roll() | 1)
    }
    return value
}

func bigint(_ seed: UInt32, _ n: Int, _ rounds: Int) -> UInt32 {
    var dice = Dice(seed)
    var total: UInt32 = 0
    for _ in 0..<rounds {
        let a = product(&dice, n), b = product(&dice, n)
        total = fold(total, fnv(String(a * (b + 1)).utf8))
    }
    return total
}
