ns arena.jobs.matrix
  :require
    arena.kit :refer $ to-i32 u32-shr roll fold-step

defstruct MatRes (:seed Number) (:rows (List (List Number)))

defn gen-matrix (seed n)
  fn-type $ Fn Number Number (-> MatRes)
  let
      rows-buf $ &buf-list:new
    loop
        i 0
        s seed
      if (= i n) (MatRes :seed s :rows (&buf-list:to-list rows-buf))
        let
            row-buf $ &buf-list:new
            ns $ loop
                j 0
                cur s
              if (= j n) cur
                let
                    nx $ roll cur
                    v $ &number:rem (u32-shr nx 8) 1000
                  &buf-list:push row-buf v
                  recur (+ j 1) nx
          &buf-list:push rows-buf (&buf-list:to-list row-buf)
          recur (+ i 1) ns

defn transpose (mat n)
  fn-type $ Fn (List (List Number)) Number (-> (List (List Number)))
  let
      cols-buf $ &buf-list:new
      _ $ loop
          j 0
        if (= j n) &unit
          let
              col-buf $ &buf-list:new
            loop
                i 0
              if (= i n) &unit
                let
                    row $ .unwrap-or (.get mat i) ([])
                    v $ .unwrap-or (.get row j) 0
                  &buf-list:push col-buf v
                  recur (+ i 1)
            &buf-list:push cols-buf (&buf-list:to-list col-buf)
            recur (+ j 1)
    &buf-list:to-list cols-buf

defn dot (row col n)
  fn-type $ Fn (List Number) (List Number) Number (-> Number)
  loop
      k 0
      acc 0
    if (= k n) acc
      let
          p $ .unwrap-or (.get row k) 0
          q $ .unwrap-or (.get col k) 0
        recur (+ k 1) (+ acc (* p q))

defn run (seed n)
  fn-type $ Fn Number Number (-> Number)
  let
      ra $ gen-matrix (to-i32 seed) n
      rb $ gen-matrix (:seed ra) n
      a $ :rows ra
      bt $ transpose (:rows rb) n
    loop
        i 0
        total 0
      if (= i n) total
        let
            row $ .unwrap-or (.get a i) ([])
            nt $ loop
                j 0
                acc total
              if (= j n) acc
                let
                    col $ .unwrap-or (.get bt j) ([])
                    cell $ dot row col n
                  recur (+ j 1) (fold-step acc (to-i32 (floor cell)))
          recur (+ i 1) nt
