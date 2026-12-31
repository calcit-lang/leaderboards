import Foundation

func files(_ seed: UInt32, _ n: Int) throws -> UInt32 {
    var dice = Dice(seed)
    let path = "chore.txt"
    try (0..<n).map { _ in dice.word() + "\n" }.joined().write(toFile: path, atomically: true, encoding: .utf8)
    let text = try String(contentsOfFile: path, encoding: .utf8)
    try FileManager.default.removeItem(atPath: path)
    return text.split(separator: "\n").reduce(0) { fold($0, fnv($1.utf8)) }
}
