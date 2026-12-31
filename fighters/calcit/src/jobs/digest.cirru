ns arena.jobs.digest
  :require
    arena.kit :refer $ roll
    calcit.std.hash.wit :refer $ sha256-bytes
    calcit.std.encoding :refer $ hex-decode-bytes

defn run (seed n rounds)
  fn-type $ Fn Number Number Number (-> Number)
  let
      buf $ assert-type (&buf-list:new) (BufList Number)
      raw $ loop
          i 0
          x $ bit-or seed 0
        if (= i n) (&buf-list:to-list buf)
          let
              nx $ roll x
            &buf-list:push buf (bit-ushr nx 24)
            recur (+ i 1) nx
      h0 $ sha256-bytes (buffer:from-bytes raw)
      h-final $ loop
          r 0
          cur h0
        if (= r rounds) cur
          match (hex-decode-bytes cur)
            (:ok bs) (recur (+ r 1) (sha256-bytes (buffer:from-bytes bs)))
            (:err _) |
    match (hex-decode-bytes h-final)
      (:ok bs)
        let
            b0 $ .unwrap-or (.get bs 0) 0
            b1 $ .unwrap-or (.get bs 1) 0
            b2 $ .unwrap-or (.get bs 2) 0
            b3 $ .unwrap-or (.get bs 3) 0
          bit-or (bit-shl b0 24) (bit-or (bit-shl b1 16) (bit-or (bit-shl b2 8) b3))
      (:err _) 0
