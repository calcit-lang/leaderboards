import LRUCache

func lru(_ seed: UInt32, _ room: Int, _ steps: Int) -> UInt32 {
    var dice = Dice(seed)
    let cache = LRUCache<UInt32, (value: UInt32, since: Int)>(countLimit: room)
    var total: UInt32 = 0
    for now in 0..<steps {
        let x = dice.roll()
        let key = (x >> 8) % UInt32(room * 2)
        if let entry = cache.value(forKey: key), now - entry.since < room {
            total = fold(total, entry.value)
        } else {
            cache.setValue((x, now), forKey: key)
            total = fold(total, 1)
        }
    }
    return total
}
