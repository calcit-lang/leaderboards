private let program = """
    get 0 push 1664525 mul push 1013904223 add set 0
    get 0 push 13 shr push 255 and set 2
    get 2 load get 0 xor push 5 rot get 2 store
    get 1 get 2 load add set 1
    get 3 push 4294967295 add set 3
    get 3 jump 0 halt
    """

private enum Op: String {
    case push, get, set, load, store, add, mul, xor, and, shr, rot, jump, halt
}

private struct Instruction {
    let op: Op
    var arg: UInt32 = 0
}

private func assemble(_ text: String) -> [Instruction] {
    var code: [Instruction] = []
    for token in text.split(whereSeparator: \.isWhitespace) {
        if let arg = UInt32(token) {
            code[code.count - 1].arg = arg
        } else {
            code.append(Instruction(op: Op(rawValue: String(token))!))
        }
    }
    return code
}

private func execute(_ code: [Instruction], _ start: [UInt32]) -> UInt32 {
    var slots = start, memory = [UInt32](repeating: 0, count: 256), stack: [UInt32] = [], at = 0
    while true {
        let arg = code[at].arg, op = code[at].op
        at += 1
        switch op {
        case .push: stack.append(arg)
        case .get: stack.append(slots[Int(arg)])
        case .set: slots[Int(arg)] = stack.removeLast()
        case .load: stack.append(memory[Int(stack.removeLast())])
        case .store:
            let place = Int(stack.removeLast())
            memory[place] = stack.removeLast()
        case .jump:
            if stack.removeLast() != 0 {
                at = Int(arg)
            }
        case .halt: return slots[1]
        case .add, .mul, .xor, .and, .shr, .rot:
            let b = stack.removeLast(), a = stack.removeLast()
            switch op {
            case .add: stack.append(a &+ b)
            case .mul: stack.append(a &* b)
            case .xor: stack.append(a ^ b)
            case .and: stack.append(a & b)
            case .rot: stack.append(a << b | a >> (32 - b))
            default: stack.append(a >> b)
            }
        }
    }
}

func vm(_ seed: UInt32, _ loops: Int) -> UInt32 {
    execute(assemble(program), [seed, 0, 0, UInt32(loops)])
}
