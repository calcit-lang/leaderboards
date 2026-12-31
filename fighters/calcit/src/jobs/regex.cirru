ns arena.jobs.regex
  :require
    arena.kit :refer $ to-i32 to-u32 u32-shr roll roll-word fold-step

defn is-lower (code)
  fn-type $ Fn Number (-> Bool)
  and (>= code 97) (<= code 122)

defn is-digit (code)
  fn-type $ Fn Number (-> Bool)
  and (>= code 48) (<= code 57)

defn char-at (s i)
  fn-type $ Fn String Number (-> Number)
  get-char-code $ .unwrap-or (.nth s i) |

defn has-tld (s len pos)
  fn-type $ Fn String Number Number (-> Bool)
  if (> (+ pos 3) len) false
    let
        c0 $ char-at s pos
        c1 $ char-at s (+ pos 1)
        c2 $ char-at s (+ pos 2)
      or
        and (= c0 99) (and (= c1 111) (= c2 109))
        or
          and (= c0 111) (and (= c1 114) (= c2 103))
          and (= c0 110) (and (= c1 101) (= c2 116))

defn skip-lower (s len pos)
  fn-type $ Fn String Number Number (-> Number)
  loop
      i pos
    if (and (< i len) (is-lower (char-at s i)))
      recur (+ i 1)
      , i

defn skip-digit (s len pos)
  fn-type $ Fn String Number Number (-> Number)
  loop
      i pos
    if (and (< i len) (is-digit (char-at s i)))
      recur (+ i 1)
      , i

defn match-end (s len after-letters)
  fn-type $ Fn String Number Number (-> Number)
  let
      after-digits $ skip-digit s len after-letters
    if (= after-digits after-letters) -1
      if (or (>= after-digits len) (not= (char-at s after-digits) 64)) -1
        let
            dom-start $ + after-digits 1
            dom-end $ skip-lower s len dom-start
          if (= dom-end dom-start) -1
            if (or (>= dom-end len) (not= (char-at s dom-end) 46)) -1
              let
                  tld-start $ + dom-end 1
                if (has-tld s len tld-start) (+ tld-start 3) -1

defn build-letter (seed n)
  fn-type $ Fn Number Number (-> String)
  let
      buf $ &buf-list:new
    loop
        i 0
        x $ to-i32 seed
      if (= i n) (.join-string (&buf-list:to-list buf) "| ")
        let
            x1 $ roll x
            kind $ u32-shr x1 30
            rw1 $ roll-word x1
            p0 $ :word rw1
            x2 $ :seed rw1
            need-num $ or (= kind 0) (= kind 2)
            x3 $ if need-num (roll x2) x2
            p1 $ if need-num
              str p0 (bit-and (u32-shr x3 20) 255)
              , p0
          if (< kind 3)
            let
                rw2 $ roll-word x3
                p2 $ str p1 |@ (:word rw2) |.
                x4 $ :seed rw2
              if (= kind 2)
                do
                  &buf-list:push buf (str p2 |xyz)
                  recur (+ i 1) x4
                let
                    x5 $ roll x4
                    r $ &number:rem (to-u32 x5) 3
                    tld $ if (= r 0) |com
                      if (= r 1) |org |net
                  &buf-list:push buf (str p2 tld)
                  recur (+ i 1) x5
            do
              &buf-list:push buf p1
              recur (+ i 1) x3

defn scan-piece (piece offset total)
  fn-type $ Fn String Number Number (-> Number)
  let
      len $ count piece
    loop
        i 0
        acc total
      if (>= i len) acc
        if (is-lower (char-at piece i))
          let
              after-letters $ skip-lower piece len i
              end-pos $ match-end piece len after-letters
            if (> end-pos 0)
              recur end-pos (fold-step acc (+ offset end-pos))
              recur after-letters acc
          recur (+ i 1) acc

defn run (seed n)
  fn-type $ Fn Number Number (-> Number)
  let
      text $ build-letter seed n
      pieces $ split text "| "
      num-pieces $ count pieces
    loop
        idx 0
        offset 0
        total 0
      if (= idx num-pieces) total
        let
            piece $ .unwrap-or (.get pieces idx) |
            ntotal $ scan-piece piece offset total
          recur (+ idx 1) (+ offset (+ (count piece) 1)) ntotal
