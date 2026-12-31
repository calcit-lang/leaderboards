private protocol Shape {
    init(state: UInt32)
    mutating func hit(_ x: UInt32) -> UInt32
}

private struct Adder: Shape {
    var state: UInt32

    mutating func hit(_ x: UInt32) -> UInt32 {
        state &+= x
        return state >> 3
    }
}

private struct Scaler: Shape {
    var state: UInt32

    mutating func hit(_ x: UInt32) -> UInt32 {
        state = (state ^ x) &* 31
        return state >> 5
    }
}

private struct Turner: Shape {
    var state: UInt32

    mutating func hit(_ x: UInt32) -> UInt32 {
        state = (state << 5 | state >> 27) &+ x
        return state
    }
}

private struct Counter: Shape {
    var state: UInt32

    mutating func hit(_ x: UInt32) -> UInt32 {
        state &+= 1
        return state &* x
    }
}

private struct Mixer: Shape {
    var state: UInt32

    mutating func hit(_ x: UInt32) -> UInt32 {
        state = (state &+ x) ^ state >> 7
        return state >> 1
    }
}

func shapes(_ seed: UInt32, _ steps: Int) -> UInt32 {
    let kinds: [any Shape.Type] = [Adder.self, Scaler.self, Turner.self, Counter.self, Mixer.self]
    var dice = Dice(seed)
    var shapes = (0..<1024).map { _ in
        let x = dice.roll()
        return kinds[Int(x % 5)].init(state: x)
    }
    var x = dice.x
    for _ in 0..<steps {
        x = next(x) ^ shapes[Int(x >> 12 & 1023)].hit(x)
    }
    for i in shapes.indices {
        x = x &* 33 &+ shapes[i].hit(1)
    }
    return x
}
