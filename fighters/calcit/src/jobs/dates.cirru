ns arena.jobs.dates
  :require
    arena.kit :refer $ to-u32 roll fnv-str fold-step
    calcit.std.utc-date :refer $ UtcDateTime from-epoch-ms to-epoch-ms format-ymd parse-ymd weekday-mon0

defn run (seed n)
  fn-type $ Fn Number Number (-> Number)
  loop
      i 0
      x $ bit-or seed 0
      total 0
    if (= i n) total
      let
          nx $ roll x
          days $ &number:rem (to-u32 nx) 40000
          dt $ from-epoch-ms (* days 86400000)
          text $ format-ymd (:year dt) (:month dt) (:day dt)
        match (parse-ymd text)
          (:ok cd)
            let
                round-days $ / (to-epoch-ms (UtcDateTime :year (:year cd) :month (:month cd) :day (:day cd) :hour 0 :minute 0 :second 0 :millisecond 0)) 86400000
              if (not= round-days days) 0
                let
                    wday $ + (weekday-mon0 (:year cd) (:month cd) (:day cd)) 1
                    h $ fnv-str (str text "| " wday)
                  recur (+ i 1) nx (fold-step total h)
          (:err _) 0
