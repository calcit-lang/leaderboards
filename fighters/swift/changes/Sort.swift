private struct Record {
    let key: UInt32
    let id: UInt32
}

func sort(_ seed: UInt32, _ n: Int) -> UInt32 {
    var dice = Dice(seed)
    var records = (0..<UInt32(n)).map { Record(key: dice.roll() >> 20, id: $0) }
    records.sort { ($0.key, $1.id) < ($1.key, $0.id) }
    return records.reduce(0) { fold($0, $1.id ^ $1.key) }
}
