ns arena.jobs.base64
  :require
    arena.kit :refer $ roll fnv-step
    calcit.std.encoding :refer $ base64-encode-bytes base64-decode-bytes

defn fnv-chunk (h s)
  fn-type $ Fn Number String (-> Number)
  let
      n $ count s
    loop
        i 0
        cur h
      if (= i n) cur
        recur (+ i 1) (fnv-step cur (get-char-code (.unwrap-or (.nth s i) |)))

defn run (seed n)
  fn-type $ Fn Number Number (-> Number)
  loop
      i 0
      x $ bit-or seed 0
      h 2166136261
    if (>= i n) h
      let
          chunk-len $ let ((rem (- n i))) (if (< rem 48) rem 48)
          buf $ &buf-list:new
          nx $ loop
              j 0
              cur x
            if (= j chunk-len) cur
              let
                  next-x $ roll cur
                &buf-list:push buf (bit-ushr next-x 24)
                recur (+ j 1) next-x
          chunk $ &buf-list:to-list buf
          encoded $ base64-encode-bytes chunk
        match (base64-decode-bytes encoded)
          (:ok decoded)
            if (= decoded chunk)
              recur (+ i chunk-len) nx (fnv-chunk h encoded)
              , 0
          (:err _) 0
