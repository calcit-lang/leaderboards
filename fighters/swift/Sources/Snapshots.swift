private final class Node {
    let key: UInt32
    let left: Node?
    let right: Node?

    init(_ key: UInt32, left: Node? = nil, right: Node? = nil) {
        self.key = key
        self.left = left
        self.right = right
    }
}

/// Returns a new tree and leaves the old one as it was.
private func insert(_ key: UInt32, into node: Node?) -> Node {
    guard let node else { return Node(key) }
    if key < node.key {
        return Node(node.key, left: insert(key, into: node.left), right: node.right)
    }
    if key > node.key {
        return Node(node.key, left: node.left, right: insert(key, into: node.right))
    }
    return node
}

func snapshots(_ seed: UInt32, _ n: Int) -> UInt32 {
    var dice = Dice(seed)
    var tree: Node?
    var versions: [Node?] = []
    for _ in 0..<n {
        tree = insert(dice.roll() >> 12, into: tree)
        versions.append(tree)
    }
    var total: UInt32 = 0
    for _ in 0..<n {
        var node = versions[Int(dice.roll()) % n]
        let key = dice.roll() >> 12
        var last: UInt32 = 0
        while let here = node, last != key {
            last = here.key
            node = key < last ? here.left : here.right
        }
        total = fold(total, last)
    }
    return total
}
