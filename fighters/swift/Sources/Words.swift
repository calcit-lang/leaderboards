func words(_ seed: UInt32, _ n: Int) -> UInt32 {
    var dice = Dice(seed)
    var counts: [String: UInt32] = [:]
    for _ in 0..<n {
        counts[dice.word(), default: 0] += 1
    }
    let sum = counts.reduce(0) { $0 &+ fnv($1.key.utf8) &* $1.value &* $1.value }
    return sum ^ UInt32(counts.count)
}
