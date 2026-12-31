private typealias Grid = [[UInt8]]

private func step(_ grid: Grid) -> Grid {
    let size = grid.count
    return grid.indices.map { y in
        let above = grid[(y + size - 1) % size], row = grid[y], below = grid[(y + 1) % size]
        return row.indices.map { x in
            let left = (x + size - 1) % size, right = (x + 1) % size
            var near = above[left] + above[x] + above[right]
            near += row[left] + row[right]
            near += below[left] + below[x] + below[right]
            return near == 3 || near == 2 && row[x] == 1 ? 1 : 0
        }
    }
}

func life(_ seed: UInt32, _ size: Int, _ rounds: Int) -> UInt32 {
    var dice = Dice(seed)
    var grid: Grid = (0..<size).map { _ in (0..<size).map { _ in dice.roll() >> 30 == 0 ? 1 : 0 } }
    for _ in 0..<rounds {
        grid = step(grid)
    }
    return grid.joined().reduce(0) { fold($0, UInt32($1)) }
}
