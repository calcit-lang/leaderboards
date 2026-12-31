ns arena.jobs.words
  :require
    arena.kit :refer $ to-i32 u32-add u32-mul roll-word RolledWord fnv-str

defn run (seed n)
  fn-type $ Fn Number Number (-> Number)
  let
      counts $ loop
          i 0
          s $ to-i32 seed
          m $ {}
        if (= i n) m
          let
              rw $ roll-word s
              w $ :word rw
              c $ .unwrap-or (.get m w) 0
            recur (+ i 1) (:seed rw) (assoc m w (+ c 1))
      sum $ foldl (keys counts) 0
        fn (acc w)
          fn-type $ Fn Number String (-> Number)
          let
              c $ to-i32 (.unwrap-or (.get counts w) 0)
              h $ fnv-str w
              cc $ u32-mul c c
            u32-add acc (u32-mul h cc)
    bit-xor sum (to-i32 (count counts))
