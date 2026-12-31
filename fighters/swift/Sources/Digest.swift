import Crypto
import Foundation

func digest(_ seed: UInt32, _ n: Int, _ rounds: Int) -> UInt32 {
    var dice = Dice(seed)
    var data = Data((0..<n).map { _ in UInt8(dice.roll() >> 24) })
    for _ in 0...rounds {
        data = Data(SHA256.hash(data: data))
    }
    return data.prefix(4).reduce(0) { $0 << 8 | UInt32($1) }
}
