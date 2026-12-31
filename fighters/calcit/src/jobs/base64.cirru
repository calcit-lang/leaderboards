ns arena.jobs.base64
  :require
    arena.kit :refer $ roll fnv-str
    calcit.std.encoding :refer $ base64-encode-bytes base64-decode-bytes

defn run (seed n)
  fn-type $ Fn Number Number (-> Number)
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
      encoded $ base64-encode-bytes raw
    match (base64-decode-bytes encoded)
      (:ok decoded)
        if (= decoded raw) (fnv-str encoded) 0
      (:err _) 0
