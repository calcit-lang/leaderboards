private final class Node {
    let count: Int
    let id: Int
    let children: (left: Node, right: Node)?

    init(count: Int, id: Int, children: (Node, Node)? = nil) {
        self.count = count
        self.id = id
        self.children = children
    }
}

private struct Code {
    var bits: UInt32 = 0
    var size = 0
}

private func plant(_ data: [UInt8]) -> Node {
    var counts = [Int](repeating: 0, count: 256)
    for byte in data {
        counts[Int(byte)] += 1
    }
    var nodes = counts.enumerated().filter { $0.element > 0 }.map { Node(count: $0.element, id: $0.offset) }
    var made = 256
    while nodes.count > 1 {
        nodes.sort { ($0.count, $0.id) > ($1.count, $1.id) }
        let a = nodes.removeLast(), b = nodes.removeLast()
        nodes.append(Node(count: a.count + b.count, id: made, children: (a, b)))
        made += 1
    }
    return nodes[0]
}

private func fill(_ table: inout [Code], from node: Node, _ code: Code = Code()) {
    if let (left, right) = node.children {
        fill(&table, from: left, Code(bits: code.bits << 1, size: code.size + 1))
        fill(&table, from: right, Code(bits: code.bits << 1 | 1, size: code.size + 1))
    } else {
        table[node.id] = code
    }
}

private func pack(_ data: [UInt8], _ table: [Code]) -> (packed: [UInt8], total: Int) {
    var out: [UInt8] = [], hold: UInt32 = 0, held = 0, total = 0
    for byte in data {
        let code = table[Int(byte)]
        hold = hold << code.size | code.bits
        held += code.size
        total += code.size
        while held >= 8 {
            held -= 8
            out.append(UInt8(truncatingIfNeeded: hold >> held))
        }
    }
    if held > 0 {
        out.append(UInt8(truncatingIfNeeded: hold << (8 - held)))
    }
    return (out, total)
}

private func unpack(_ packed: [UInt8], _ total: Int, _ tree: Node) -> [UInt8] {
    var out: [UInt8] = [], node = tree
    for i in 0..<total {
        if let (left, right) = node.children {
            node = packed[i >> 3] >> (7 - i & 7) & 1 == 1 ? right : left
        }
        if node.children == nil {
            out.append(UInt8(node.id))
            node = tree
        }
    }
    return out
}

func squeeze(_ seed: UInt32, _ n: Int) -> UInt32 {
    var dice = Dice(seed)
    let data = (0..<n).map { _ in UInt8((dice.roll() & dice.roll()) >> 28) }
    let tree = plant(data)
    var table = [Code](repeating: Code(), count: 256)
    fill(&table, from: tree)
    let (packed, total) = pack(data, table)
    return unpack(packed, total, tree) == data ? fnv(packed) ^ UInt32(total) : 0
}
