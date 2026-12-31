private final class Node {
    let value: UInt32
    let children: (left: Node, right: Node)?

    init(_ depth: Int, _ x: UInt32) {
        value = x
        children = depth == 0 ? nil : (Node(depth - 1, next(x)), Node(depth - 1, next(x) &+ 1))
    }

    func sum() -> UInt32 {
        guard let (left, right) = children else { return value }
        return (left.sum() &* 31 ^ right.sum()) &+ value
    }
}

func trees(_ seed: UInt32, _ depth: Int, _ rounds: Int) -> UInt32 {
    let kept = Node(depth, seed)
    var total: UInt32 = 0
    for r in 0..<UInt32(rounds) {
        total = total &* 33 &+ Node(depth, seed &+ r).sum()
    }
    return total ^ kept.sum()
}
