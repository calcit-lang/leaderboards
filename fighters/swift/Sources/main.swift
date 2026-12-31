import Foundation

func run(_ job: Substring, _ seed: UInt32, _ n: [Int]) throws -> UInt32 {
    switch job {
    case "base64": base64(seed, n[0])
    case "bigint": bigint(seed, n[0], n[1])
    case "csv": try csv(seed, n[0])
    case "dates": try dates(seed, n[0])
    case "digest": digest(seed, n[0], n[1])
    case "files": try files(seed, n[0])
    case "json": try json(seed, n[0])
    case "life": life(seed, n[0], n[1])
    case "lru": lru(seed, n[0], n[1])
    case "markdown": markdown(seed, n[0])
    case "matrix": matrix(seed, n[0])
    case "mix": mix(seed, n[0])
    case "nbody": nbody(seed, n[0])
    case "parse": parse(seed, n[0], n[1])
    case "regex": regex(seed, n[0])
    case "route": route(seed, n[0])
    case "shapes": shapes(seed, n[0])
    case "sieve": sieve(seed, n[0])
    case "snapshots": snapshots(seed, n[0])
    case "sort": sort(seed, n[0])
    case "squeeze": squeeze(seed, n[0])
    case "trees": trees(seed, n[0], n[1])
    case "vm": vm(seed, n[0])
    case "words": words(seed, n[0])
    default: fatalError("no job called \(job)")
    }
}

while let line = readLine() {
    let words = line.split(separator: " ")
    let answer = try run(words[0], UInt32(words[1])!, words.dropFirst(2).map { Int($0)! })
    print(String(format: "%08x", answer))
    fflush(nil)
}
