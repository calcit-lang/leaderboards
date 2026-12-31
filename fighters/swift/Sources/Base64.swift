import Foundation

func base64(_ seed: UInt32, _ n: Int) -> UInt32 {
    var dice = Dice(seed)
    let data = Data((0..<n).map { _ in UInt8(dice.roll() >> 24) })
    let text = data.base64EncodedString()
    return Data(base64Encoded: text) == data ? fnv(text.utf8) : 0
}
