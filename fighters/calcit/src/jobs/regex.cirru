ns arena.jobs.regex
  :require
    arena.kit :refer $ to-u32 roll roll-word fold-step
    regex.wit :refer $ find-all

defn build-pieces (seed n)
  fn-type $ Fn Number Number (-> (List String))
  let
      buf $ &buf-list:new
    loop
        i 0
        x $ bit-or seed 0
      if (= i n) (&buf-list:to-list buf)
        let
            x1 $ roll x
            kind $ bit-ushr x1 30
            rw1 $ roll-word x1
            p0 $ :word rw1
            x2 $ :seed rw1
            need-num $ or (= kind 0) (= kind 2)
            x3 $ if need-num (roll x2) x2
            p1 $ if need-num
              str p0 (bit-and (bit-ushr x3 20) 255)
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

defn run (seed n)
  fn-type $ Fn Number Number (-> Number)
  let
      pieces $ build-pieces seed n
      text $ .join-string pieces "| "
      num-pieces $ count pieces
    match (find-all "|[a-z]+[0-9]+@[a-z]+\\.(com|org|net)" text)
      (:ok matches)
        let
            num-matches $ count matches
          loop
              idx 0
              m-idx 0
              offset 0
              total 0
            if (or (= idx num-pieces) (= m-idx num-matches)) total
              let
                  piece $ .unwrap-or (.get pieces idx) |
                  end-pos $ + offset (count piece)
                  next-off $ + end-pos 1
                if (= piece (.unwrap-or (.get matches m-idx) |))
                  recur (+ idx 1) (+ m-idx 1) next-off (fold-step total end-pos)
                  recur (+ idx 1) m-idx next-off total
      (:err _) 0
