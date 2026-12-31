func words(_ seed: UInt32, _ n: Int) -> UInt32 {
    var dice = Dice(seed)
    var counts: [String: UInt32] = [:]
    for _ in 0..<n {
        counts[dice.word(), default: 0] += 1
    }
    let top = counts.sorted { ($1.value, $0.key) < ($0.value, $1.key) }.prefix(10)
    return top.reduce(0) { fold($0, fnv($1.key.utf8) &+ $1.value) }
}
