ns arena.jobs.digest
  :require
    arena.kit :refer $ to-i32 u32-add u32-shr roll

defstruct ShaState
  :h0 Number
  :h1 Number
  :h2 Number
  :h3 Number
  :h4 Number
  :h5 Number
  :h6 Number
  :h7 Number

defstruct BlockRoll
  :seed Number
  :w0 Number
  :w1 Number
  :w2 Number
  :w3 Number
  :w4 Number
  :w5 Number
  :w6 Number
  :w7 Number
  :w8 Number
  :w9 Number
  :w10 Number
  :w11 Number
  :w12 Number
  :w13 Number
  :w14 Number
  :w15 Number

defstruct WordRoll (:seed Number) (:word Number)

def SHA-K $ []
  to-i32 0x428a2f98
  to-i32 0x71374491
  to-i32 0xb5c0fbcf
  to-i32 0xe9b5dba5
  to-i32 0x3956c25b
  to-i32 0x59f111f1
  to-i32 0x923f82a4
  to-i32 0xab1c5ed5
  to-i32 0xd807aa98
  to-i32 0x12835b01
  to-i32 0x243185be
  to-i32 0x550c7dc3
  to-i32 0x72be5d74
  to-i32 0x80deb1fe
  to-i32 0x9bdc06a7
  to-i32 0xc19bf174
  to-i32 0xe49b69c1
  to-i32 0xefbe4786
  to-i32 0x0fc19dc6
  to-i32 0x240ca1cc
  to-i32 0x2de92c6f
  to-i32 0x4a7484aa
  to-i32 0x5cb0a9dc
  to-i32 0x76f988da
  to-i32 0x983e5152
  to-i32 0xa831c66d
  to-i32 0xb00327c8
  to-i32 0xbf597fc7
  to-i32 0xc6e00bf3
  to-i32 0xd5a79147
  to-i32 0x06ca6351
  to-i32 0x14292967
  to-i32 0x27b70a85
  to-i32 0x2e1b2138
  to-i32 0x4d2c6dfc
  to-i32 0x53380d13
  to-i32 0x650a7354
  to-i32 0x766a0abb
  to-i32 0x81c2c92e
  to-i32 0x92722c85
  to-i32 0xa2bfe8a1
  to-i32 0xa81a664b
  to-i32 0xc24b8b70
  to-i32 0xc76c51a3
  to-i32 0xd192e819
  to-i32 0xd6990624
  to-i32 0xf40e3585
  to-i32 0x106aa070
  to-i32 0x19a4c116
  to-i32 0x1e376c08
  to-i32 0x2748774c
  to-i32 0x34b0bcb5
  to-i32 0x391c0cb3
  to-i32 0x4ed8aa4a
  to-i32 0x5b9cca4f
  to-i32 0x682e6ff3
  to-i32 0x748f82ee
  to-i32 0x78a5636f
  to-i32 0x84c87814
  to-i32 0x8cc70208
  to-i32 0x90befffa
  to-i32 0xa4506ceb
  to-i32 0xbef9a3f7
  to-i32 0xc67178f2

defn init-state ()
  fn-type $ Fn (-> ShaState)
  ShaState :h0 (to-i32 0x6a09e667) :h1 (to-i32 0xbb67ae85) :h2 (to-i32 0x3c6ef372) :h3 (to-i32 0xa54ff53a) :h4 (to-i32 0x510e527f) :h5 (to-i32 0x9b05688c) :h6 (to-i32 0x1f83d9ab) :h7 (to-i32 0x5be0cd19)

defn rotr (x n)
  fn-type $ Fn Number Number (-> Number)
  bit-or (u32-shr x n) (bit-shl x (- 32 n))

defn compress (st w0 w1 w2 w3 w4 w5 w6 w7 w8 w9 w10 w11 w12 w13 w14 w15)
  fn-type $ Fn ShaState Number Number Number Number Number Number Number Number Number Number Number Number Number Number Number Number (-> ShaState)
  loop
      i 0
      a $ :h0 st
      b $ :h1 st
      c $ :h2 st
      d $ :h3 st
      e $ :h4 st
      f $ :h5 st
      g $ :h6 st
      h $ :h7 st
      v0 w0
      v1 w1
      v2 w2
      v3 w3
      v4 w4
      v5 w5
      v6 w6
      v7 w7
      v8 w8
      v9 w9
      v10 w10
      v11 w11
      v12 w12
      v13 w13
      v14 w14
      v15 w15
    if (= i 64)
      ShaState :h0 (u32-add (:h0 st) a) :h1 (u32-add (:h1 st) b) :h2 (u32-add (:h2 st) c) :h3 (u32-add (:h3 st) d) :h4 (u32-add (:h4 st) e) :h5 (u32-add (:h5 st) f) :h6 (u32-add (:h6 st) g) :h7 (u32-add (:h7 st) h)
      let
          s1 $ bit-xor (bit-xor (rotr e 6) (rotr e 11)) (rotr e 25)
          ch $ bit-xor (bit-and e f) (bit-and (bit-xor e -1) g)
          ki $ .unwrap-or (.get SHA-K i) 0
          t1 $ u32-add (u32-add (u32-add (u32-add h s1) ch) ki) v0
          s0 $ bit-xor (bit-xor (rotr a 2) (rotr a 13)) (rotr a 22)
          maj $ bit-xor (bit-xor (bit-and a b) (bit-and a c)) (bit-and b c)
          t2 $ u32-add s0 maj
          ss0 $ bit-xor (bit-xor (rotr v1 7) (rotr v1 18)) (u32-shr v1 3)
          ss1 $ bit-xor (bit-xor (rotr v14 17) (rotr v14 19)) (u32-shr v14 10)
          next-w $ u32-add (u32-add (u32-add ss1 v9) ss0) v0
        recur (+ i 1)
          u32-add t1 t2
          , a b c
          u32-add d t1
          , e f g
          , v1 v2 v3 v4 v5 v6 v7 v8 v9 v10 v11 v12 v13 v14 v15 next-w

defn roll-word-be (seed)
  fn-type $ Fn Number (-> WordRoll)
  let
      x1 $ roll seed
      b0 $ u32-shr x1 24
      x2 $ roll x1
      b1 $ u32-shr x2 24
      x3 $ roll x2
      b2 $ u32-shr x3 24
      x4 $ roll x3
      b3 $ u32-shr x4 24
      w $ bit-or (bit-shl b0 24) (bit-or (bit-shl b1 16) (bit-or (bit-shl b2 8) b3))
    WordRoll :seed x4 :word w

defn roll-block (seed)
  fn-type $ Fn Number (-> BlockRoll)
  let
      r0 $ roll-word-be seed
      r1 $ roll-word-be (:seed r0)
      r2 $ roll-word-be (:seed r1)
      r3 $ roll-word-be (:seed r2)
      r4 $ roll-word-be (:seed r3)
      r5 $ roll-word-be (:seed r4)
      r6 $ roll-word-be (:seed r5)
      r7 $ roll-word-be (:seed r6)
      r8 $ roll-word-be (:seed r7)
      r9 $ roll-word-be (:seed r8)
      r10 $ roll-word-be (:seed r9)
      r11 $ roll-word-be (:seed r10)
      r12 $ roll-word-be (:seed r11)
      r13 $ roll-word-be (:seed r12)
      r14 $ roll-word-be (:seed r13)
      r15 $ roll-word-be (:seed r14)
    BlockRoll :seed (:seed r15) :w0 (:word r0) :w1 (:word r1) :w2 (:word r2) :w3 (:word r3) :w4 (:word r4) :w5 (:word r5) :w6 (:word r6) :w7 (:word r7) :w8 (:word r8) :w9 (:word r9) :w10 (:word r10) :w11 (:word r11) :w12 (:word r12) :w13 (:word r13) :w14 (:word r14) :w15 (:word r15)

defn pack-word (bytes off)
  fn-type $ Fn (List Number) Number (-> Number)
  let
      b0 $ .unwrap-or (.get bytes off) 0
      b1 $ .unwrap-or (.get bytes (+ off 1)) 0
      b2 $ .unwrap-or (.get bytes (+ off 2)) 0
      b3 $ .unwrap-or (.get bytes (+ off 3)) 0
    bit-or (bit-shl b0 24) (bit-or (bit-shl b1 16) (bit-or (bit-shl b2 8) b3))

defn compress-bytes (st bytes off)
  fn-type $ Fn ShaState (List Number) Number (-> ShaState)
  compress st
    pack-word bytes off
    pack-word bytes (+ off 4)
    pack-word bytes (+ off 8)
    pack-word bytes (+ off 12)
    pack-word bytes (+ off 16)
    pack-word bytes (+ off 20)
    pack-word bytes (+ off 24)
    pack-word bytes (+ off 28)
    pack-word bytes (+ off 32)
    pack-word bytes (+ off 36)
    pack-word bytes (+ off 40)
    pack-word bytes (+ off 44)
    pack-word bytes (+ off 48)
    pack-word bytes (+ off 52)
    pack-word bytes (+ off 56)
    pack-word bytes (+ off 60)

defn sha256-stream (seed n)
  fn-type $ Fn Number Number (-> ShaState)
  let
      full-blocks $ floor (/ n 64)
      rem-bytes $ &number:rem n 64
    loop
        blk 0
        x $ to-i32 seed
        st $ init-state
      if (= blk full-blocks)
        let
            buf $ &buf-list:new
            tail-bytes $ loop
                i 0
                cur x
              if (= i rem-bytes)
                let
                    total-tail $ if (< rem-bytes 56) 64 128
                    pad-zeros $ - (- total-tail rem-bytes) 9
                    bit-hi $ floor (/ n 536870912)
                    bit-lo $ to-i32 (* n 8)
                  &buf-list:push buf 128
                  loop
                      z 0
                    if (= z pad-zeros) &unit
                      do
                        &buf-list:push buf 0
                        recur (+ z 1)
                  &buf-list:push buf (bit-and (u32-shr bit-hi 24) 255)
                  &buf-list:push buf (bit-and (u32-shr bit-hi 16) 255)
                  &buf-list:push buf (bit-and (u32-shr bit-hi 8) 255)
                  &buf-list:push buf (bit-and bit-hi 255)
                  &buf-list:push buf (bit-and (u32-shr bit-lo 24) 255)
                  &buf-list:push buf (bit-and (u32-shr bit-lo 16) 255)
                  &buf-list:push buf (bit-and (u32-shr bit-lo 8) 255)
                  &buf-list:push buf (bit-and bit-lo 255)
                  &buf-list:to-list buf
                let
                    nx $ roll cur
                  &buf-list:push buf (u32-shr nx 24)
                  recur (+ i 1) nx
            st1 $ compress-bytes st tail-bytes 0
          if (= (count tail-bytes) 128)
            compress-bytes st1 tail-bytes 64
            , st1
        let
            b $ roll-block x
            nst $ compress st
              :w0 b
              :w1 b
              :w2 b
              :w3 b
              :w4 b
              :w5 b
              :w6 b
              :w7 b
              :w8 b
              :w9 b
              :w10 b
              :w11 b
              :w12 b
              :w13 b
              :w14 b
              :w15 b
          recur (+ blk 1) (:seed b) nst

defn sha256-digest32 (st)
  fn-type $ Fn ShaState (-> ShaState)
  compress (init-state)
    :h0 st
    :h1 st
    :h2 st
    :h3 st
    :h4 st
    :h5 st
    :h6 st
    :h7 st
    to-i32 0x80000000
    , 0 0 0 0 0 0 256

defn run (seed n rounds)
  fn-type $ Fn Number Number Number (-> Number)
  let
      st0 $ sha256-stream seed n
    loop
        r 0
        st st0
      if (= r rounds) (:h0 st)
        recur (+ r 1) (sha256-digest32 st)
