ns arena.jobs.base64
  :require
    arena.kit :refer $ to-i32 u32-shr roll fnv-step

def B64-ALPHA |ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/

defn b64-char (idx)
  fn-type $ Fn Number (-> String)
  .unwrap-or (.nth B64-ALPHA idx) |A

defn b64-val (code)
  fn-type $ Fn Number (-> Number)
  cond
    (and (>= code 65) (<= code 90)) (- code 65)
    (and (>= code 97) (<= code 122)) (- code 71)
    (and (>= code 48) (<= code 57)) (+ code 4)
    (= code 43) 62
    (= code 47) 63
    true -1

defn b64-encode (data)
  fn-type $ Fn (List Number) (-> String)
  let
      n $ count data
      buf $ &buf-list:new
    loop
        i 0
      if (>= i n) (.join-string (&buf-list:to-list buf) |)
        let
            b0 $ .unwrap-or (.get data i) 0
            rem $ - n i
          if (>= rem 3)
            let
                b1 $ .unwrap-or (.get data (+ i 1)) 0
                b2 $ .unwrap-or (.get data (+ i 2)) 0
                v $ bit-or (bit-shl b0 16) (bit-or (bit-shl b1 8) b2)
              &buf-list:push buf
                str
                  b64-char (bit-and (bit-shr v 18) 63)
                  b64-char (bit-and (bit-shr v 12) 63)
                  b64-char (bit-and (bit-shr v 6) 63)
                  b64-char (bit-and v 63)
              recur (+ i 3)
            if (= rem 2)
              let
                  b1 $ .unwrap-or (.get data (+ i 1)) 0
                  v $ bit-or (bit-shl b0 16) (bit-shl b1 8)
                &buf-list:push buf
                  str
                    b64-char (bit-and (bit-shr v 18) 63)
                    b64-char (bit-and (bit-shr v 12) 63)
                    b64-char (bit-and (bit-shr v 6) 63)
                    , |=
                recur (+ i 2)
              let
                  v $ bit-shl b0 16
                &buf-list:push buf
                  str
                    b64-char (bit-and (bit-shr v 18) 63)
                    b64-char (bit-and (bit-shr v 12) 63)
                    , |==
                recur (+ i 1)

defn b64-decode-chars (chars)
  fn-type $ Fn (List String) (-> (List Number))
  let
      n $ count chars
      buf $ &buf-list:new
      _ $ loop
          i 0
        if (>= i n) &unit
          let
              c0 $ get-char-code (.unwrap-or (.get chars i) |)
              c1 $ get-char-code (.unwrap-or (.get chars (+ i 1)) |)
              c2 $ get-char-code (.unwrap-or (.get chars (+ i 2)) |)
              c3 $ get-char-code (.unwrap-or (.get chars (+ i 3)) |)
              v0 $ b64-val c0
              v1 $ b64-val c1
              v2 $ if (= c2 61) 0 (b64-val c2)
              v3 $ if (= c3 61) 0 (b64-val c3)
              w $ bit-or (bit-shl v0 18) (bit-or (bit-shl v1 12) (bit-or (bit-shl v2 6) v3))
            &buf-list:push buf (bit-and (bit-shr w 16) 255)
            if (not= c2 61)
              &buf-list:push buf (bit-and (bit-shr w 8) 255)
              , &unit
            if (not= c3 61)
              &buf-list:push buf (bit-and w 255)
              , &unit
            recur (+ i 4)
    &buf-list:to-list buf

defn fnv-chars (chars)
  fn-type $ Fn (List String) (-> Number)
  let
      n $ count chars
    loop
        i 0
        h $ to-i32 2166136261
      if (= i n) h
        let
            ch $ .unwrap-or (.get chars i) |
            b $ get-char-code ch
          recur (+ i 1) (fnv-step h b)

defn bytes-eq? (a b)
  fn-type $ Fn (List Number) (List Number) (-> Bool)
  let
      na $ count a
    if (not= na (count b)) false
      loop
          i 0
        if (= i na) true
          if (= (.unwrap-or (.get a i) -1) (.unwrap-or (.get b i) -2))
            recur (+ i 1)
            , false

defn run (seed n)
  fn-type $ Fn Number Number (-> Number)
  let
      buf $ &buf-list:new
      _ $ loop
          i 0
          x $ to-i32 seed
        if (= i n) &unit
          let
              nx $ roll x
            &buf-list:push buf (u32-shr nx 24)
            recur (+ i 1) nx
      data $ &buf-list:to-list buf
      text $ b64-encode data
      chars $ split text |
      decoded $ b64-decode-chars chars
    if (bytes-eq? decoded data) (fnv-chars chars) 0
