ns arena.jobs.bigint
  :require
    arena.kit :refer $ to-i32 to-u32 roll fnv-step fold-step

def BASE 1000000

defstruct ProdResult (:seed Number) (:limbs (List Number))

defn big-mul-u32 (limbs factor)
  fn-type $ Fn (List Number) Number (-> (List Number))
  let
      n $ count limbs
      buf $ &buf-list:new
      _ $ loop
          i 0
          carry 0
        if (= i n)
          loop
              c carry
            if (= c 0) &unit
              let
                  lo $ &number:rem c BASE
                  hi $ floor (/ c BASE)
                &buf-list:push buf lo
                recur hi
          let
              v $ + (* (.unwrap-or (.get limbs i) 0) factor) carry
              lo $ &number:rem v BASE
              hi $ floor (/ v BASE)
            &buf-list:push buf lo
            recur (+ i 1) hi
    &buf-list:to-list buf

defn big-add-one (limbs)
  fn-type $ Fn (List Number) (-> (List Number))
  let
      n $ count limbs
      buf $ &buf-list:new
    loop
        i 0
        carry 1
      if (= i n)
        do
          if (> carry 0) (&buf-list:push buf carry) &unit
          &buf-list:to-list buf
        let
            s $ + (.unwrap-or (.get limbs i) 0) carry
          if (>= s BASE)
            do
              &buf-list:push buf (- s BASE)
              recur (+ i 1) 1
            do
              &buf-list:push buf s
              recur (+ i 1) 0

defn big-mul (a b)
  fn-type $ Fn (List Number) (List Number) (-> (List Number))
  let
      na $ count a
      nb $ count b
      out-len $ + na nb
      buf $ &buf-list:new
      _ $ loop
          k 0
          carry 0
        if (= k out-len)
          loop
              c carry
            if (= c 0) &unit
              let
                  lo $ &number:rem c BASE
                  hi $ floor (/ c BASE)
                &buf-list:push buf lo
                recur hi
          let
              i-start $ let ((d $ + (- k nb) 1))
                if (> d 0) d 0
              i-end $ if (< k na) k (- na 1)
              sum $ loop
                  i i-start
                  acc carry
                if (> i i-end) acc
                  let
                      ai $ .unwrap-or (.get a i) 0
                      bj $ .unwrap-or (.get b (- k i)) 0
                    recur (+ i 1) (+ acc (* ai bj))
              lo $ &number:rem sum BASE
              hi $ floor (/ sum BASE)
            &buf-list:push buf lo
            recur (+ k 1) hi
    &buf-list:to-list buf

defn fnv-digits-padded (h v)
  fn-type $ Fn Number Number (-> Number)
  let
      d5 $ floor (/ v 100000)
      r5 $ &number:rem v 100000
      d4 $ floor (/ r5 10000)
      r4 $ &number:rem r5 10000
      d3 $ floor (/ r4 1000)
      r3 $ &number:rem r4 1000
      d2 $ floor (/ r3 100)
      r2 $ &number:rem r3 100
      d1 $ floor (/ r2 10)
      d0 $ &number:rem r2 10
      h1 $ fnv-step h (+ 48 d5)
      h2 $ fnv-step h1 (+ 48 d4)
      h3 $ fnv-step h2 (+ 48 d3)
      h4 $ fnv-step h3 (+ 48 d2)
      h5 $ fnv-step h4 (+ 48 d1)
    fnv-step h5 (+ 48 d0)

defn fnv-digits-top (h v)
  fn-type $ Fn Number Number (-> Number)
  let
      s $ str v
      n $ count s
    loop
        i 0
        cur h
      if (= i n) cur
        let
            ch $ .unwrap-or (.nth s i) |0
          recur (+ i 1) (fnv-step cur (get-char-code ch))

defn fnv-big (limbs)
  fn-type $ Fn (List Number) (-> Number)
  let
      top-idx $ loop
          i $ - (count limbs) 1
        if (<= i 0) 0
          if (= (.unwrap-or (.get limbs i) 0) 0)
            recur (- i 1)
            , i
      h0 $ to-i32 2166136261
      h1 $ fnv-digits-top h0 (.unwrap-or (.get limbs top-idx) 0)
    loop
        i $ - top-idx 1
        h h1
      if (< i 0) h
        recur (- i 1) (fnv-digits-padded h (.unwrap-or (.get limbs i) 0))

defn product (seed n)
  fn-type $ Fn Number Number (-> ProdResult)
  loop
      i 0
      x seed
      limbs $ [] 1
    if (= i n) (ProdResult :seed x :limbs limbs)
      let
          nx $ roll x
          factor $ to-u32 (bit-or nx 1)
        recur (+ i 1) nx (big-mul-u32 limbs factor)

defn run (seed n rounds)
  fn-type $ Fn Number Number Number (-> Number)
  loop
      r 0
      x $ to-i32 seed
      total 0
    if (= r rounds) total
      let
          pa $ product x n
          pb $ product (:seed pa) n
          b1 $ big-add-one (:limbs pb)
          prod $ big-mul (:limbs pa) b1
          h $ fnv-big prod
        recur (+ r 1) (:seed pb) (fold-step total h)
