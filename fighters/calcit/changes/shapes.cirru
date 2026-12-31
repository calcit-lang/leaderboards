ns arena.jobs.shapes
  :require
    arena.kit :refer $ to-i32 to-u32 u32-add u32-mul u32-shr u32-rotl roll

defenum Shape
  :adder Number
  :scaler Number
  :turner Number
  :counter Number
  :mixer Number

defstruct HitResult
  :shape Shape
  :out Number

defstruct InitGrid
  :grid (List (List Shape))
  :seed Number

defstruct InitRow
  :row (List Shape)
  :seed Number

defn make-shape (x)
  fn-type $ Fn Number (-> Shape)
  let
      kind $ &number:rem (to-u32 x) 5
    cond
      (= kind 0) (Shape :adder x)
      (= kind 1) (Shape :scaler x)
      (= kind 2) (Shape :turner x)
      (= kind 3) (Shape :counter x)
      true (Shape :mixer x)

defn hit-shape (s x)
  fn-type $ Fn Shape Number (-> HitResult)
  match s
    (:adder st)
      let
          st1 $ u32-add st x
        HitResult :shape (Shape :adder st1) :out (u32-shr st1 3)
    (:scaler st)
      let
          st1 $ u32-mul (bit-xor st x) 31
        HitResult :shape (Shape :scaler st1) :out (u32-shr st1 5)
    (:turner st)
      let
          st1 $ u32-add (u32-rotl st 5) x
        HitResult :shape (Shape :turner st1) :out st1
    (:counter st)
      let
          st1 $ u32-add st 1
        HitResult :shape (Shape :counter st1) :out (u32-mul st1 x)
    (:mixer st)
      let
          st1 $ bit-xor (u32-add st x) (u32-shr st 7)
        HitResult :shape (Shape :mixer st1) :out (u32-shr st1 1)

defn build-row (seed)
  fn-type $ Fn Number (-> InitRow)
  let
      empty-row $ []
    loop
        j 0
        cur seed
        row empty-row
      if (= j 32) (InitRow :row row :seed cur)
        let
            nx $ roll cur
          recur (+ j 1) nx (append row (make-shape nx))

defn build-grid (seed)
  fn-type $ Fn Number (-> InitGrid)
  let
      empty-grid $ []
    loop
        i 0
        cur seed
        grid empty-grid
      if (= i 32) (InitGrid :grid grid :seed cur)
        let
            res $ build-row cur
          recur (+ i 1) (:seed res) (append grid (:row res))

defn run (seed steps)
  fn-type $ Fn Number Number (-> Number)
  let
      init $ build-grid (to-i32 seed)
      grid0 $ :grid init
      x0 $ :seed init
      after-steps $ loop
          i 0
          x x0
          grid grid0
        if (= i steps) (InitGrid :grid grid :seed x)
          let
              idx $ bit-and (u32-shr x 12) 1023
              hi $ bit-shr idx 5
              lo $ bit-and idx 31
              row $ .unwrap (.get grid hi)
              sh $ .unwrap (.get row lo)
              hr $ hit-shape sh x
              row1 $ assoc row lo (:shape hr)
              grid1 $ assoc grid hi row1
              nx $ bit-xor (roll x) (:out hr)
            recur (+ i 1) nx grid1
      final-grid $ :grid after-steps
      x1 $ :seed after-steps
    loop
        hi 0
        x x1
      if (= hi 32) x
        let
            row $ .unwrap (.get final-grid hi)
            x2 $ loop
                lo 0
                cx x
              if (= lo 32) cx
                let
                    sh $ .unwrap (.get row lo)
                    hr $ hit-shape sh 1
                  recur (+ lo 1) (u32-add (u32-mul cx 33) (:out hr))
          recur (+ hi 1) x2
