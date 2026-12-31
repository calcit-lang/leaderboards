ns arena.jobs.life
  :require
    arena.kit :refer $ to-i32 u32-shr roll fold-step

defn step-row (above row below size)
  fn-type $ Fn (List Number) (List Number) (List Number) Number (-> (List Number))
  let
      buf $ &buf-list:new
      last-i $ - size 1
      al0 $ .unwrap-or (.get above last-i) 0
      ac0 $ .unwrap-or (.get above 0) 0
      rl0 $ .unwrap-or (.get row last-i) 0
      rc0 $ .unwrap-or (.get row 0) 0
      bl0 $ .unwrap-or (.get below last-i) 0
      bc0 $ .unwrap-or (.get below 0) 0
      _ $ loop
          x 0
          al al0
          ac ac0
          rl rl0
          rc rc0
          bl bl0
          bc bc0
        if (= x size) &unit
          let
              xr $ if (= (+ x 1) size) 0 (+ x 1)
              ar $ .unwrap-or (.get above xr) 0
              rr $ .unwrap-or (.get row xr) 0
              br $ .unwrap-or (.get below xr) 0
              near $ + al (+ ac (+ ar (+ rl (+ rr (+ bl (+ bc br))))))
              cell $ if (or (= near 3) (and (= near 2) (= rc 1))) 1 0
            &buf-list:push buf cell
            recur (+ x 1) ac ar rc rr bc br
    &buf-list:to-list buf

defn step (grid size)
  fn-type $ Fn (List (List Number)) Number (-> (List (List Number)))
  let
      out $ &buf-list:new
      last-i $ - size 1
      _ $ loop
          y 0
        if (= y size) &unit
          let
              yp $ if (= y 0) last-i (- y 1)
              yn $ if (= (+ y 1) size) 0 (+ y 1)
              above $ .unwrap-or (.get grid yp) ([])
              row $ .unwrap-or (.get grid y) ([])
              below $ .unwrap-or (.get grid yn) ([])
            &buf-list:push out (step-row above row below size)
            recur (+ y 1)
    &buf-list:to-list out

defn gen-grid (seed size)
  fn-type $ Fn Number Number (-> (List (List Number)))
  let
      out $ &buf-list:new
      _ $ loop
          y 0
          s seed
        if (= y size) &unit
          let
              row-buf $ &buf-list:new
              ns $ loop
                  x 0
                  cur s
                if (= x size) cur
                  let
                      nx $ roll cur
                      cell $ if (= (u32-shr nx 30) 0) 1 0
                    &buf-list:push row-buf cell
                    recur (+ x 1) nx
            &buf-list:push out (&buf-list:to-list row-buf)
            recur (+ y 1) ns
    &buf-list:to-list out

defn run (seed size rounds)
  fn-type $ Fn Number Number Number (-> Number)
  let
      init-grid $ gen-grid (to-i32 seed) size
      final-grid $ loop
          r 0
          g init-grid
        if (= r rounds) g
          recur (+ r 1) (step g size)
    loop
        y 0
        total 0
      if (= y size) total
        let
            row $ .unwrap-or (.get final-grid y) ([])
            nt $ loop
                x 0
                acc total
              if (= x size) acc
                let
                    c $ .unwrap-or (.get row x) 0
                  recur (+ x 1) (fold-step acc c)
          recur (+ y 1) nt
