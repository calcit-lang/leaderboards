ns arena.jobs.mix
  :require
    arena.kit :refer $ u32-add

defn run (seed steps)
  fn-type $ Fn Number Number (-> Number)
  let
      salt 2654435761
    loop
        i 0
        x $ bit-or seed 0
      if (= i steps) x
        let
            x1 $ bit-imul (bit-xor x (bit-ushr x 13)) 1597334677
            x2 $ u32-add (bit-xor x1 (bit-ushr x1 15)) (bit-xor i salt)
          recur (+ i 1) x2
