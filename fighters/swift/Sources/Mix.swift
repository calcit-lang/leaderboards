func mix(_ seed: UInt32, _ steps: Int) -> UInt32 {
    var x = seed
    for i in 0..<UInt32(steps) {
        x = (x ^ x >> 13) &* 1597334677
        x = (x ^ x >> 15) &+ (i ^ 2654435761)
    }
    return x
}
