ns arena.kit

defn to-i32 (x)
  fn-type $ Fn Number (-> Number)
  let
      m $ &number:rem x 4294967296
    if (>= m 2147483648) (- m 4294967296)
      if (< m -2147483648) (+ m 4294967296) m

defn to-u32 (x)
  fn-type $ Fn Number (-> Number)
  if (< x 0) (+ x 4294967296) x

defn u32-add (a b)
  fn-type $ Fn Number Number (-> Number)
  let
      s $ + a b
    if (>= s 2147483648) (- s 4294967296)
      if (< s -2147483648) (+ s 4294967296) s

defn u32-sub (a b)
  fn-type $ Fn Number Number (-> Number)
  let
      s $ - a b
    if (>= s 2147483648) (- s 4294967296)
      if (< s -2147483648) (+ s 4294967296) s

defn u32-shr (x n)
  fn-type $ Fn Number Number (-> Number)
  bit-or (bit-ushr x n) 0

defn u32-rotl (x n)
  fn-type $ Fn Number Number (-> Number)
  let
      r $ bit-and n 31
    if (= r 0) (bit-or x 0)
      bit-or (bit-shl x r) (bit-ushr x (- 32 r))

defn u32-mul (a b)
  fn-type $ Fn Number Number (-> Number)
  bit-imul a b

defn u32-hex (x)
  fn-type $ Fn Number (-> String)
  let
      digits |0123456789abcdef
    loop
        i 0
        out |
      if (= i 8) out
        let
            nib $ bit-and (bit-ushr x (* (- 7 i) 4)) 15
            ch $ .unwrap-or (.nth digits nib) |0
          recur (+ i 1) (str out ch)

defn roll (x)
  fn-type $ Fn Number (-> Number)
  u32-add (bit-imul x 1664525) 1013904223

defstruct RolledWord (:seed Number) (:word String)

defn roll-word (x)
  fn-type $ Fn Number (-> RolledWord)
  let
      x1 $ roll x
      len $ + 3 (bit-ushr x1 30)
      alpha |abcdefghijklmnop
    loop
        i 0
        cur x1
        out |
      if (= i len) (RolledWord :seed cur :word out)
        let
            nx $ roll cur
            ch $ .unwrap-or (.nth alpha (bit-and (bit-ushr nx 24) 15)) |a
          recur (+ i 1) nx (str out ch)

defn fnv-step (h b)
  fn-type $ Fn Number Number (-> Number)
  bit-imul (bit-xor h b) 16777619

defn fnv-str (s)
  fn-type $ Fn String (-> Number)
  let
      n $ count s
    loop
        i 0
        h 2166136261
      if (= i n) h
        let
            ch $ .unwrap-or (.nth s i) |
            b $ get-char-code ch
          recur (+ i 1) (fnv-step h b)

defn fold-step (total v)
  fn-type $ Fn Number Number (-> Number)
  u32-add (bit-imul total 31) v

defn parse-int (s)
  fn-type $ Fn String (-> Number)
  .unwrap-or (parse-float s) 0
