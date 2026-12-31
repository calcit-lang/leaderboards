ns arena.jobs.sieve
  :require
    arena.kit :refer $ to-i32 to-u32 fold-step

defn is-prime-odd? (n)
  fn-type $ Fn Number (-> Bool)
  loop
      d 3
    if (> (* d d) n) true
      if (= (&number:rem n d) 0) false
        recur (+ d 2)

defn small-odd-primes (limit)
  fn-type $ Fn Number (-> (List Number))
  let
      buf $ &buf-list:new
      _ $ loop
          p 3
        if (> p limit) &unit
          do
            if (is-prime-odd? p) (&buf-list:push buf p) &unit
            recur (+ p 2)
    &buf-list:to-list buf

defn scan-word (w base top total)
  fn-type $ Fn Number Number Number Number (-> Number)
  if (or (= w -1) (> base top)) total
    loop
        b 0
        v base
        acc total
      if (or (= b 32) (> v top)) acc
        let
            bit $ bit-and (bit-shr w b) 1
            nacc $ if (= bit 0) (fold-step acc (to-i32 v)) acc
          recur (+ b 1) (+ v 2) nacc

defn first-odd-mult (p lo)
  fn-type $ Fn Number Number (-> Number)
  let
      pp $ * p p
    if (>= pp lo) pp
      let
          rem0 $ &number:rem lo p
          m0 $ if (= rem0 0) lo (+ lo (- p rem0))
        if (= (&number:rem m0 2) 0) (+ m0 p) m0

defn sieve-segment (lo top primes np total)
  fn-type $ Fn Number Number (List Number) Number Number (-> Number)
  let
      hi $ + lo 512
    loop
        pi 0
        m 0
        step 0
        w0 0
        w1 0
        w2 0
        w3 0
        w4 0
        w5 0
        w6 0
        w7 0
      if (= m 0)
        if (= pi np)
          let
              t0 $ scan-word w0 lo top total
              t1 $ scan-word w1 (+ lo 64) top t0
              t2 $ scan-word w2 (+ lo 128) top t1
              t3 $ scan-word w3 (+ lo 192) top t2
              t4 $ scan-word w4 (+ lo 256) top t3
              t5 $ scan-word w5 (+ lo 320) top t4
              t6 $ scan-word w6 (+ lo 384) top t5
            scan-word w7 (+ lo 448) top t6
          let
              p $ .unwrap-or (.get primes pi) 3
              start $ first-odd-mult p lo
            if (>= start hi)
              recur (+ pi 1) 0 0 w0 w1 w2 w3 w4 w5 w6 w7
              recur pi start (* p 2) w0 w1 w2 w3 w4 w5 w6 w7
        let
            idx $ bit-shr (- m lo) 1
            wi $ bit-shr idx 5
            mask $ bit-shl 1 (bit-and idx 31)
            nm $ + m step
            npi $ if (>= nm hi) (+ pi 1) pi
            next-m $ if (>= nm hi) 0 nm
          cond
            (= wi 0) (recur npi next-m step (bit-or w0 mask) w1 w2 w3 w4 w5 w6 w7)
            (= wi 1) (recur npi next-m step w0 (bit-or w1 mask) w2 w3 w4 w5 w6 w7)
            (= wi 2) (recur npi next-m step w0 w1 (bit-or w2 mask) w3 w4 w5 w6 w7)
            (= wi 3) (recur npi next-m step w0 w1 w2 (bit-or w3 mask) w4 w5 w6 w7)
            (= wi 4) (recur npi next-m step w0 w1 w2 w3 (bit-or w4 mask) w5 w6 w7)
            (= wi 5) (recur npi next-m step w0 w1 w2 w3 w4 (bit-or w5 mask) w6 w7)
            (= wi 6) (recur npi next-m step w0 w1 w2 w3 w4 w5 (bit-or w6 mask) w7)
            true (recur npi next-m step w0 w1 w2 w3 w4 w5 w6 (bit-or w7 mask))

defn run (seed n)
  fn-type $ Fn Number Number (-> Number)
  let
      top $ + n (&number:rem (to-u32 (to-i32 seed)) 1000)
    if (< top 2) 0
      let
          limit $ floor (sqrt top)
          primes $ small-odd-primes limit
          np $ count primes
          _ $ .unwrap (.get primes np)
        loop
            lo 3
            total $ fold-step 0 2
          if (> lo top) total
            recur (+ lo 512) (sieve-segment lo top primes np total)
