ns arena.jobs.parse
  :require
    arena.kit :refer $ to-i32 to-u32 u32-add u32-sub u32-mul u32-shr roll

defstruct ParseRes (:val Number) (:at Number)

defn new-str-buf ()
  fn-type $ Fn (-> (BufList String))
  &buf-list:new

defn new-num-buf ()
  fn-type $ Fn (-> (BufList Number))
  &buf-list:new

defn sheet (seed terms)
  fn-type $ Fn Number Number (-> String)
  let
      buf $ new-str-buf
    loop
        i 0
        s seed
        depth 0
      if (= i terms)
        loop
            d 0
          if (= d depth)
            .join-string (&buf-list:to-list buf) |
            do
              &buf-list:push buf "|)"
              recur (+ d 1)
        let
            s1 $ if (> i 0)
              let
                  ns $ roll s
                  op-idx $ bit-and (u32-shr ns 28) 3
                  op-str $ cond
                    (= op-idx 1) "| - "
                    (= op-idx 2) "| * "
                    (= op-idx 3) "| / "
                    true "| + "
                &buf-list:push buf op-str
                , ns
              , s
            s2 $ roll s1
            depth2 $ if (and (= (u32-shr s2 30) 0) (< depth 8))
              do
                &buf-list:push buf "|("
                + depth 1
              , depth
            s3 $ roll s2
            _ $ if (not= (u32-shr s3 28) 0)
              &buf-list:push buf (str (bit-and (u32-shr s3 8) 65535))
              &buf-list:push buf |x
            s4 $ roll s3
            depth3 $ if (and (= (u32-shr s4 30) 0) (> depth2 0))
              do
                &buf-list:push buf "|)"
                - depth2 1
              , depth2
          recur (+ i 1) s4 depth3

defn text-to-codes (text)
  fn-type $ Fn String (-> (List Number))
  let
      parts $ split text "| "
      pn $ count parts
      buf $ loop
          pi 0
          b $ new-num-buf
        if (= pi pn) b
          let
              part $ .unwrap-or (.get parts pi) |
              chars $ split part |
              cn $ count chars
              b1 $ loop
                  ci 0
                  bb b
                if (= ci cn) bb
                  let
                      ch $ .unwrap-or (.get chars ci) |
                    recur (+ ci 1) (&buf-list:push bb (get-char-code ch))
            if (< (+ pi 1) pn)
              recur (+ pi 1) (&buf-list:push b1 32)
              recur (+ pi 1) b1
    &buf-list:to-list buf

defstruct StackState (:vals (List Number)) (:vp Number) (:ops (List Number)) (:op-p Number) (:err Bool)

defn make-zeros (n)
  fn-type $ Fn Number (-> (List Number))
  let
      buf $ loop
          i 0
          b $ new-num-buf
        if (= i n) b
          recur (+ i 1) (&buf-list:push b 0)
    &buf-list:to-list buf

defn apply-op (a b op)
  fn-type $ Fn Number Number Number (-> Number)
  cond
    (= op 43) (u32-add a b)
    (= op 45) (u32-sub a b)
    (= op 47) (to-i32 (floor (/ (to-u32 a) (to-u32 b))))
    true (u32-mul a b)

defn reduce-while (vals vp ops op-p min-prec)
  fn-type $ Fn (List Number) Number (List Number) Number Number (-> StackState)
  loop
      vs vals
      v vp
      os ops
      o op-p
    if (= o 0)
      StackState :vals vs :vp v :ops os :op-p o :err false
      let
          top $ .unwrap-or (.get os (- o 1)) 0
          prec $ cond
            (or (= top 42) (= top 47)) 2
            (or (= top 43) (= top 45)) 1
            true 0
        if (>= prec min-prec)
          let
              b $ .unwrap-or (.get vs (- v 1)) 0
              a $ .unwrap-or (.get vs (- v 2)) 0
            if (and (= top 47) (= b 0))
              StackState :vals vs :vp v :ops os :op-p o :err true
              let
                  r $ apply-op a b top
                recur (assoc vs (- v 2) r) (- v 1) os (- o 1)
          StackState :vals vs :vp v :ops os :op-p o :err false

defn eval-codes (codes n x vals0 ops0)
  fn-type $ Fn (List Number) Number Number (List Number) (List Number) (-> Number)
  loop
      i 0
      vs vals0
      vp 0
      os ops0
      op-p 0
    if (>= i n)
      let
          fin $ reduce-while vs vp os op-p 1
        if (:err fin) 57005 (.unwrap-or (.get (:vals fin) 0) 0)
      let
          c $ .unwrap-or (.get codes i) 0
        cond
          (= c 32)
            recur (+ i 1) vs vp os op-p
          (= c 120)
            recur (+ i 1) (assoc vs vp x) (+ vp 1) os op-p
          (= c 40)
            recur (+ i 1) vs vp (assoc os op-p 40) (+ op-p 1)
          (= c 41)
            let
                st $ reduce-while vs vp os op-p 1
              if (:err st) 57005
                recur (+ i 1) (:vals st) (:vp st) (:ops st) (- (:op-p st) 1)
          (or (= c 42) (= c 47))
            let
                st $ reduce-while vs vp os op-p 2
                no (:op-p st)
              if (:err st) 57005
                recur (+ i 1) (:vals st) (:vp st) (assoc (:ops st) no c) (+ no 1)
          (or (= c 43) (= c 45))
            let
                st $ reduce-while vs vp os op-p 1
                no (:op-p st)
              if (:err st) 57005
                recur (+ i 1) (:vals st) (:vp st) (assoc (:ops st) no c) (+ no 1)
          true
            let
                num-res $ loop
                    j i
                    acc 0
                  if (>= j n)
                    ParseRes :val (to-i32 acc) :at j
                    let
                        d $ .unwrap-or (.get codes j) 0
                      if (and (>= d 48) (<= d 57))
                        recur (+ j 1) (+ (* acc 10) (- d 48))
                        ParseRes :val (to-i32 acc) :at j
              recur (:at num-res) (assoc vs vp (:val num-res)) (+ vp 1) os op-p

defn run (seed terms rounds)
  fn-type $ Fn Number Number Number (-> Number)
  let
      seed32 $ to-i32 seed
      text $ sheet seed32 terms
      codes $ text-to-codes text
      n $ count codes
      vals0 $ make-zeros 64
      ops0 $ make-zeros 64
    loop
        r 0
        total 0
      if (= r rounds) total
        let
            v $ eval-codes codes n (u32-add seed32 r) vals0 ops0
            next-total $ u32-add (u32-mul total 33) v
          recur (+ r 1) next-total
