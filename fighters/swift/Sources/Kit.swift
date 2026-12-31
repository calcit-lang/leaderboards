func next(_ x: UInt32) -> UInt32 {
    x &* 1664525 &+ 1013904223
}

struct Dice {
    var x: UInt32

    init(_ seed: UInt32) {
        x = seed
    }

    mutating func roll() -> UInt32 {
        x = next(x)
        return x
    }

    mutating func word() -> String {
        let letters = (0..<3 + roll() >> 30).map { _ in UInt8(ascii: "a") + UInt8(roll() >> 24 & 15) }
        return String(decoding: letters, as: UTF8.self)
    }
}

func fnv(_ data: some Sequence<UInt8>) -> UInt32 {
    data.reduce(2166136261) { ($0 ^ UInt32($1)) &* 16777619 }
}

/// One step of the running total most jobs answer with.
func fold(_ total: UInt32, _ n: UInt32) -> UInt32 {
    total &* 31 &+ n
}
