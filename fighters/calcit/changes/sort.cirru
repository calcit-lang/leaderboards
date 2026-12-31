ns arena.jobs.sort
  :require
    arena.kit :refer $ to-i32 u32-shr roll fold-step

defn new-num-buf ()
  fn-type $ Fn (-> (BufList Number))
  &buf-list:new

defn run (seed n)
  fn-type $ Fn Number Number (-> Number)
  let
      bbuf $ &buf-list:new
      _ $ loop
          k 0
        if (= k 4096) &unit
          do
            &buf-list:push bbuf (new-num-buf)
            recur (+ k 1)
      buckets $ &buf-list:to-list bbuf
      _ $ loop
          i 0
          s $ to-i32 seed
        if (= i n) &unit
          let
              nx $ roll s
              key $ u32-shr nx 20
            match (.get buckets key)
              (:some b) (&buf-list:push b i)
              (:none) &unit
            recur (+ i 1) nx
    loop
        k 0
        total 0
      if (= k 4096) total
        let
            nt $ match (.get buckets k)
              (:none) total
              (:some b)
                let
                    ids $ &buf-list:to-list b
                    len $ count ids
                  loop
                      j 0
                      acc total
                    if (= j len) acc
                      let
                          id $ .unwrap-or (.get ids (- (- len 1) j)) 0
                        recur (+ j 1) (fold-step acc (bit-xor (to-i32 id) (to-i32 k)))
          recur (+ k 1) nt
