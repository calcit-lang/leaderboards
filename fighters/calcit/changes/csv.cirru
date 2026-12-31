ns arena.jobs.csv
  :require
    arena.kit :refer $ to-i32 u32-shr roll roll-word fold-step parse-int

def CITIES $ [] |cairo |lima |oslo |tokyo

defstruct FieldResult (:value String) (:next Number)

defn escape-csv (s)
  fn-type $ Fn String (-> String)
  let
      n $ count s
      dq $ char-from-code 34
      needs-quote $ loop
          i 0
        if (= i n) false
          let
              c $ get-char-code (.unwrap-or (.nth s i) |)
            if (or (= c 44) (or (= c 34) (or (= c 10) (= c 13)))) true
              recur (+ i 1)
    if (not needs-quote) s
      let
          buf $ &buf-list:new
        &buf-list:push buf dq
        loop
            i 0
          if (= i n)
            do
              &buf-list:push buf dq
              .join-string (&buf-list:to-list buf) |
            let
                ch $ .unwrap-or (.nth s i) |
                c $ get-char-code ch
              if (= c 34)
                do
                  &buf-list:push buf dq
                  &buf-list:push buf dq
                &buf-list:push buf ch
              recur (+ i 1)

defn build-table (seed n)
  fn-type $ Fn Number Number (-> String)
  let
      buf $ &buf-list:new
      dq $ char-from-code 34
      nl &newline
    &buf-list:push buf |city,note,amount
    loop
        i 0
        x $ to-i32 seed
      if (= i n) (str (.join-string (&buf-list:to-list buf) nl) nl)
        let
            x1 $ roll x
            city $ .unwrap-or (.get CITIES (u32-shr x1 30)) |cairo
            x2 $ roll x1
            quoted $ u32-shr x2 31
            rw1 $ roll-word x2
            note0 $ :word rw1
            x3 $ :seed rw1
          if (= quoted 1)
            let
                rw2 $ roll-word x3
                note $ str note0 "|, " dq (:word rw2) dq
                x4 $ roll (:seed rw2)
                amount $ u32-shr x4 20
                x5 $ roll x4
                amt-str $ if (= (u32-shr x5 29) 0) |n/a (str amount)
              &buf-list:push buf (str city |, (escape-csv note) |, amt-str)
              recur (+ i 1) x5
            let
                x4 $ roll x3
                amount $ u32-shr x4 20
                x5 $ roll x4
                amt-str $ if (= (u32-shr x5 29) 0) |n/a (str amount)
              &buf-list:push buf (str city |, (escape-csv note0) |, amt-str)
              recur (+ i 1) x5

defn parse-field (text len pos)
  fn-type $ Fn String Number Number (-> FieldResult)
  if (>= pos len) (FieldResult :value | :next pos)
    let
        c0 $ get-char-code (.unwrap-or (.nth text pos) |)
      if (= c0 34)
        let
            buf $ &buf-list:new
          loop
              i $ + pos 1
            if (>= i len) (FieldResult :value (.join-string (&buf-list:to-list buf) |) :next i)
              let
                  ch $ .unwrap-or (.nth text i) |
                  c $ get-char-code ch
                if (= c 34)
                  if (and (< (+ i 1) len) (= (get-char-code (.unwrap-or (.nth text (+ i 1)) |)) 34))
                    do
                      &buf-list:push buf ch
                      recur (+ i 2)
                    FieldResult :value (.join-string (&buf-list:to-list buf) |) :next (+ i 1)
                  do
                    &buf-list:push buf ch
                    recur (+ i 1)
        let
            buf $ &buf-list:new
          loop
              i pos
            if (>= i len) (FieldResult :value (.join-string (&buf-list:to-list buf) |) :next i)
              let
                  ch $ .unwrap-or (.nth text i) |
                  c $ get-char-code ch
                if (or (= c 44) (or (= c 10) (= c 13)))
                  FieldResult :value (.join-string (&buf-list:to-list buf) |) :next i
                  do
                    &buf-list:push buf ch
                    recur (+ i 1)

defn skip-eol (text len pos)
  fn-type $ Fn String Number Number (-> Number)
  let
      p1 $ if (and (< pos len) (= (get-char-code (.unwrap-or (.nth text pos) |)) 13))
        + pos 1
        , pos
    if (and (< p1 len) (= (get-char-code (.unwrap-or (.nth text p1) |)) 10))
      + p1 1
      , p1

defn skip-comma (text len pos)
  fn-type $ Fn String Number Number (-> Number)
  if (and (< pos len) (= (get-char-code (.unwrap-or (.nth text pos) |)) 44))
    + pos 1
    , pos

defn new-num-buf ()
  fn-type $ Fn (-> (BufList Number))
  &buf-list:new

defn run (seed n)
  fn-type $ Fn Number Number (-> Number)
  let
      text $ build-table seed n
      lines $ split text &newline
      num-lines $ count lines
      bad $ new-num-buf
    loop
        idx 1
        s-cairo 0
        s-lima 0
        s-oslo 0
        s-tokyo 0
      if (>= idx num-lines)
        let
            t0 $ fold-step 0 (to-i32 s-cairo)
            t1 $ fold-step t0 (to-i32 s-lima)
            t2 $ fold-step t1 (to-i32 s-oslo)
            t3 $ fold-step t2 (to-i32 s-tokyo)
            bad-list $ &buf-list:to-list bad
            bad-len $ count bad-list
          loop
              j 0
              acc t3
            if (= j bad-len) acc
              recur (+ j 1) (fold-step acc (to-i32 (.unwrap-or (.get bad-list j) 0)))
        let
            line $ .unwrap-or (.get lines idx) |
            len $ count line
            f0 $ parse-field line len 0
            f1 $ parse-field line len (skip-comma line len (:next f0))
            f2 $ parse-field line len (skip-comma line len (:next f1))
            city $ :value f0
            amt-s $ :value f2
          if (= amt-s |n/a)
            do
              &buf-list:push bad idx
              recur (+ idx 1) s-cairo s-lima s-oslo s-tokyo
            let
                add-v $ + (parse-int amt-s) (count (:value f1))
              cond
                (= city |cairo) (recur (+ idx 1) (+ s-cairo add-v) s-lima s-oslo s-tokyo)
                (= city |lima) (recur (+ idx 1) s-cairo (+ s-lima add-v) s-oslo s-tokyo)
                (= city |oslo) (recur (+ idx 1) s-cairo s-lima (+ s-oslo add-v) s-tokyo)
                (= city |tokyo) (recur (+ idx 1) s-cairo s-lima s-oslo (+ s-tokyo add-v))
                true (recur (+ idx 1) s-cairo s-lima s-oslo s-tokyo)
