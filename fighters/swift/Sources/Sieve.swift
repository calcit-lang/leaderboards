func sieve(_ seed: UInt32, _ n: Int) -> UInt32 {
    let top = n + Int(seed % 1000)
    var crossed = [Bool](repeating: false, count: top + 1)
    var total: UInt32 = 0
    for i in 2...top where !crossed[i] {
        total = fold(total, UInt32(i))
        for k in stride(from: i * i, through: top, by: i) {
            crossed[k] = true
        }
    }
    return total
}
