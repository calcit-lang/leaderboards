ns arena.jobs.dates
  :require
    arena.kit :refer $ to-i32 to-u32 roll fnv-str fold-step

defstruct CivilDate (:year Number) (:month Number) (:day Number)

defn days-to-civil (days)
  fn-type $ Fn Number (-> CivilDate)
  let
      z $ + days 719468
      era $ floor (/ z 146097)
      doe $ - z (* era 146097)
      yoe $ floor (/ (- (+ (- doe (floor (/ doe 1460))) (floor (/ doe 36524))) (floor (/ doe 146096))) 365)
      y $ + yoe (* era 400)
      doy $ - doe (- (+ (* 365 yoe) (floor (/ yoe 4))) (floor (/ yoe 100)))
      mp $ floor (/ (+ (* 5 doy) 2) 153)
      d $ + (- doy (floor (/ (+ (* 153 mp) 2) 5))) 1
      m $ if (< mp 10) (+ mp 3) (- mp 9)
      year $ if (<= m 2) (+ y 1) y
    CivilDate :year year :month m :day d

defn civil-to-days (year month day)
  fn-type $ Fn Number Number Number (-> Number)
  let
      y $ if (<= month 2) (- year 1) year
      era $ floor (/ y 400)
      yoe $ - y (* era 400)
      mp $ if (> month 2) (- month 3) (+ month 9)
      doy $ - (+ (floor (/ (+ (* 153 mp) 2) 5)) day) 1
      doe $ + (- (+ (* yoe 365) (floor (/ yoe 4))) (floor (/ yoe 100))) doy
    - (+ (* era 146097) doe) 719468

defn pad2 (v)
  fn-type $ Fn Number (-> String)
  if (< v 10) (str |0 v) (str v)

defn pad4 (v)
  fn-type $ Fn Number (-> String)
  cond
    (< v 10) (str |000 v)
    (< v 100) (str |00 v)
    (< v 1000) (str |0 v)
    true (str v)

defn format-iso (cd)
  fn-type $ Fn CivilDate (-> String)
  str (pad4 (:year cd)) |- (pad2 (:month cd)) |- (pad2 (:day cd))

defn digit-at (s i)
  fn-type $ Fn String Number (-> Number)
  - (get-char-code (.unwrap-or (.nth s i) |0)) 48

defn parse-iso-days (s)
  fn-type $ Fn String (-> Number)
  let
      year $ + (* (digit-at s 0) 1000) (+ (* (digit-at s 1) 100) (+ (* (digit-at s 2) 10) (digit-at s 3)))
      month $ + (* (digit-at s 5) 10) (digit-at s 6)
      day $ + (* (digit-at s 8) 10) (digit-at s 9)
    civil-to-days year month day

defn run (seed n)
  fn-type $ Fn Number Number (-> Number)
  loop
      i 0
      x $ to-i32 seed
      total 0
    if (= i n) total
      let
          nx $ roll x
          days $ &number:rem (to-u32 nx) 40000
          cd $ days-to-civil days
          text $ format-iso cd
        if (not= (parse-iso-days text) days) 0
          let
              wday $ + (&number:rem (+ days 3) 7) 1
              h $ fnv-str (str text "| " wday)
            recur (+ i 1) nx (fold-step total h)
