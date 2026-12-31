ns arena.jobs.csv
  :require
    arena.kit :refer $ to-i32 roll roll-word fold-step parse-int
    calcit.std.csv :refer $ format-csv-field parse-csv-row

def CITIES $ [] |cairo |lima |oslo |tokyo

defn build-table (seed n)
  fn-type $ Fn Number Number (-> String)
  let
      buf $ &buf-list:new
      dq $ char-from-code 34
      nl &newline
    &buf-list:push buf |city,note,amount
    loop
        i 0
        x $ bit-or seed 0
      if (= i n) (str (.join-string (&buf-list:to-list buf) nl) nl)
        let
            x1 $ roll x
            city $ .unwrap-or (.get CITIES (bit-ushr x1 30)) |cairo
            x2 $ roll x1
            quoted $ bit-ushr x2 31
            rw1 $ roll-word x2
            note0 $ :word rw1
            x3 $ :seed rw1
          if (= quoted 1)
            let
                rw2 $ roll-word x3
                note $ str note0 "|, " dq (:word rw2) dq
                x4 $ roll (:seed rw2)
                amount $ bit-ushr x4 20
              &buf-list:push buf (str city |, (format-csv-field note) |, amount)
              recur (+ i 1) x4
            let
                x4 $ roll x3
                amount $ bit-ushr x4 20
              &buf-list:push buf (str city |, (format-csv-field note0) |, amount)
              recur (+ i 1) x4

defn run (seed n)
  fn-type $ Fn Number Number (-> Number)
  let
      lines $ split (build-table seed n) &newline
      num-lines $ count lines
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
          fold-step t2 (to-i32 s-tokyo)
        let
            line $ .unwrap-or (.get lines idx) |
            row $ parse-csv-row line
            city $ .unwrap-or (.get row 0) |
            note $ .unwrap-or (.get row 1) |
            amt $ .unwrap-or (.get row 2) |0
            add-v $ + (parse-int amt) (count note)
          cond
            (= city |cairo) (recur (+ idx 1) (+ s-cairo add-v) s-lima s-oslo s-tokyo)
            (= city |lima) (recur (+ idx 1) s-cairo (+ s-lima add-v) s-oslo s-tokyo)
            (= city |oslo) (recur (+ idx 1) s-cairo s-lima (+ s-oslo add-v) s-tokyo)
            (= city |tokyo) (recur (+ idx 1) s-cairo s-lima s-oslo (+ s-tokyo add-v))
            true (recur (+ idx 1) s-cairo s-lima s-oslo s-tokyo)
