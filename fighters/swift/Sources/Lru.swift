import LRUCache

func lru(_ seed: UInt32, _ room: Int, _ steps: Int) -> UInt32 {
    var dice = Dice(seed)
    let cache = LRUCache<UInt32, UInt32>(countLimit: room)
    var total: UInt32 = 0
    for _ in 0..<steps {
        let x = dice.roll()
        let key = (x >> 8) % UInt32(room * 2)
        if let value = cache.value(forKey: key) {
            total = fold(total, value)
        } else {
            cache.setValue(x, forKey: key)
            total = fold(total, 1)
        }
    }
    return total
}
