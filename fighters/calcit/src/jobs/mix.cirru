ns arena.jobs.mix
  :require
    arena.kit :refer $ to-i32 u32-add u32-mul u32-shr

defn run (seed steps)
  fn-type $ Fn Number Number (-> Number)
  let
      salt $ to-i32 2654435761
    loop
        i 0
        x $ to-i32 seed
      if (= i steps) x
        let
            x1 $ u32-mul (bit-xor x (u32-shr x 13)) 1597334677
            x2 $ u32-add (bit-xor x1 (u32-shr x1 15)) (bit-xor i salt)
          recur (+ i 1) x2
