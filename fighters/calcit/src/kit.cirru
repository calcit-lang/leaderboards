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
  if (= n 0) x
    bit-and (bit-shr x n) (bit-shr 0x7fffffff (- n 1))

defn u32-rotl (x n)
  fn-type $ Fn Number Number (-> Number)
  let
      r $ bit-and n 31
    if (= r 0) x
      bit-or (bit-shl x r) (u32-shr x (- 32 r))

defn u32-mul (a b)
  fn-type $ Fn Number Number (-> Number)
  let
      al $ bit-and a 0xffff
      ah $ bit-shr a 16
      bl $ bit-and b 0xffff
      bh $ bit-shr b 16
      lo $ * al bl
      lo32 $ if (>= lo 2147483648) (- lo 4294967296) lo
      mid $ + (* ah bl) (* al bh)
      mid32 $ if (>= mid 2147483648) (- mid 4294967296)
        if (< mid -2147483648) (+ mid 4294967296) mid
    u32-add (bit-shl (bit-and mid32 0xffff) 16) lo32

defn u32-hex (x)
  fn-type $ Fn Number (-> String)
  let
      digits |0123456789abcdef
    loop
        i 0
        out |
      if (= i 8) out
        let
            nib $ bit-and (bit-shr x (* (- 7 i) 4)) 15
            ch $ .unwrap-or (.nth digits nib) |0
          recur (+ i 1) (str out ch)

defn roll (x)
  fn-type $ Fn Number (-> Number)
  u32-add (u32-mul x 1664525) 1013904223

defstruct RolledWord (:seed Number) (:word String)

defn roll-word (x)
  fn-type $ Fn Number (-> RolledWord)
  let
      x1 $ roll x
      len $ + 3 (u32-shr x1 30)
      alpha |abcdefghijklmnop
    loop
        i 0
        cur x1
        out |
      if (= i len) (RolledWord :seed cur :word out)
        let
            nx $ roll cur
            ch $ .unwrap-or (.nth alpha (bit-and (u32-shr nx 24) 15)) |a
          recur (+ i 1) nx (str out ch)

defn fnv-step (h b)
  fn-type $ Fn Number Number (-> Number)
  u32-mul (bit-xor h b) 16777619

defn fnv-str (s)
  fn-type $ Fn String (-> Number)
  let
      n $ count s
    loop
        i 0
        h $ to-i32 2166136261
      if (= i n) h
        let
            ch $ .unwrap-or (.nth s i) |
            b $ get-char-code ch
          recur (+ i 1) (fnv-step h b)

defn fold-step (total v)
  fn-type $ Fn Number Number (-> Number)
  u32-add (u32-mul total 31) v

defn parse-int (s)
  fn-type $ Fn String (-> Number)
  .unwrap-or (parse-float s) 0
