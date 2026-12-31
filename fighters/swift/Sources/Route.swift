import HeapModule

private struct Road {
    let to: Int
    let cost: Int
}

private struct Stop: Comparable {
    let far: Int
    let at: Int

    static func < (a: Stop, b: Stop) -> Bool {
        a.far < b.far
    }
}

func route(_ seed: UInt32, _ n: Int) -> UInt32 {
    var dice = Dice(seed)
    let roads = (0..<n).map { i in
        (0..<4).map { _ in Road(to: Int(dice.roll()) % n, cost: 1 + Int(dice.roll() >> 24)) } + [Road(to: (i + 1) % n, cost: 200)]
    }
    var best = [Int](repeating: .max, count: n)
    best[0] = 0
    var queue: Heap = [Stop(far: 0, at: 0)]
    while let stop = queue.popMin() {
        guard stop.far == best[stop.at] else { continue }
        for road in roads[stop.at] where stop.far + road.cost < best[road.to] {
            best[road.to] = stop.far + road.cost
            queue.insert(Stop(far: best[road.to], at: road.to))
        }
    }
    return best.reduce(0) { fold($0, UInt32($1)) }
}
