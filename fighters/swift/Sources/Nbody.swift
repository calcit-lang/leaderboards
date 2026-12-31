private struct Body {
    var position: SIMD3<Double>
    var velocity: SIMD3<Double>
    let mass: Double
}

func nbody(_ seed: UInt32, _ steps: Int) -> UInt32 {
    var dice = Dice(seed)
    let sun = 4 * Double.pi * .pi
    var bodies = [Body(position: .zero, velocity: .zero, mass: sun)]
    for i in 1...4 {
        let far = Double(3 * i) + Double(dice.roll() >> 24) / 256
        bodies.append(Body(position: [far, 0, far / 16], velocity: [0, (sun / far).squareRoot(), 0], mass: sun / Double(1000 * i)))
    }
    for _ in 0..<steps {
        for i in bodies.indices {
            for j in bodies.indices[(i + 1)...] {
                let apart = bodies[i].position - bodies[j].position
                let near = (apart * apart).sum()
                let pull = 0.01 / (near * near.squareRoot())
                bodies[i].velocity -= apart * (bodies[j].mass * pull)
                bodies[j].velocity += apart * (bodies[i].mass * pull)
            }
        }
        for i in bodies.indices {
            bodies[i].position += bodies[i].velocity * 0.01
        }
    }
    var energy = bodies.reduce(0) { $0 + $1.mass * ($1.velocity * $1.velocity).sum() / 2 }
    for (i, a) in bodies.enumerated() {
        for b in bodies[(i + 1)...] {
            let apart = a.position - b.position
            energy -= a.mass * b.mass / (apart * apart).sum().squareRoot()
        }
    }
    return UInt32(abs(energy) * 1e7 + 0.5)
}
