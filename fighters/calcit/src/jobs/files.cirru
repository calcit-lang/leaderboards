ns arena.jobs.files
  :require
    arena.kit :refer $ to-i32 roll-word fnv-str fold-step

defn strip-cr (s)
  fn-type $ Fn String (-> String)
  let
      n $ count s
    if (and (> n 0) (= (get-char-code (.unwrap-or (.nth s (- n 1)) |)) 13))
      let
          buf $ &buf-list:new
        loop
            i 0
          if (= i (- n 1)) (.join-string (&buf-list:to-list buf) |)
            do
              &buf-list:push buf (.unwrap-or (.nth s i) |)
              recur (+ i 1)
      , s

defn run (seed n)
  fn-type $ Fn Number Number (-> Number) (:features :io)
  let
      path $ fs:path |chore.txt
      buf $ &buf-list:new
      nl &newline
      content $ loop
          i 0
          x $ to-i32 seed
        if (= i n)
          if (= n 0) | (str (.join-string (&buf-list:to-list buf) nl) nl)
          let
              rw $ roll-word x
            &buf-list:push buf (:word rw)
            recur (+ i 1) (:seed rw)
      _w $ .write-text! path content
      res $ .read-text path
      total $ match res
        (:err _e) 0
        (:ok text)
          let
              lines $ split text nl
              m $ count lines
            loop
                i 0
                acc 0
              if (= i m) acc
                let
                    line $ strip-cr (.unwrap-or (.get lines i) |)
                  if (= (count line) 0)
                    recur (+ i 1) acc
                    recur (+ i 1) (fold-step acc (fnv-str line))
      _rm $ .remove-file! path
    , total
