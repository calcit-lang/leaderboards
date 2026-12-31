ns arena.jobs.nbody
  :require
    arena.kit :refer $ to-i32 u32-shr roll

defstruct Body (:x Number) (:y Number) (:z Number) (:vx Number) (:vy Number) (:vz Number) (:mass Number)

defstruct PairOut (:a Body) (:b Body)

defn mk-body (x z vy mass)
  fn-type $ Fn Number Number Number Number (-> Body)
  Body :x x :y 0 :z z :vx 0 :vy vy :vz 0 :mass mass

defn interact (a b)
  fn-type $ Fn Body Body (-> PairOut)
  let
      dx $ - (:x a) (:x b)
      dy $ - (:y a) (:y b)
      dz $ - (:z a) (:z b)
      near $ + (* dx dx) (+ (* dy dy) (* dz dz))
      pull $ / 0.01 (* near (sqrt near))
      p $ * (:mass b) pull
      q $ * (:mass a) pull
      na $ Body :x (:x a) :y (:y a) :z (:z a) :vx (- (:vx a) (* dx p)) :vy (- (:vy a) (* dy p)) :vz (- (:vz a) (* dz p)) :mass (:mass a)
      nb $ Body :x (:x b) :y (:y b) :z (:z b) :vx (+ (:vx b) (* dx q)) :vy (+ (:vy b) (* dy q)) :vz (+ (:vz b) (* dz q)) :mass (:mass b)
    PairOut :a na :b nb

defn advance (b)
  fn-type $ Fn Body (-> Body)
  Body :x (+ (:x b) (* (:vx b) 0.01)) :y (+ (:y b) (* (:vy b) 0.01)) :z (+ (:z b) (* (:vz b) 0.01)) :vx (:vx b) :vy (:vy b) :vz (:vz b) :mass (:mass b)

defn kinetic (b)
  fn-type $ Fn Body (-> Number)
  let
      vx $ :vx b
      vy $ :vy b
      vz $ :vz b
    / (* (:mass b) (+ (* vx vx) (+ (* vy vy) (* vz vz)))) 2

defn potential (a b)
  fn-type $ Fn Body Body (-> Number)
  let
      dx $ - (:x a) (:x b)
      dy $ - (:y a) (:y b)
      dz $ - (:z a) (:z b)
    / (* (:mass a) (:mass b)) (sqrt (+ (* dx dx) (+ (* dy dy) (* dz dz))))

defn run (seed steps)
  fn-type $ Fn Number Number (-> Number)
  let
      pi 3.141592653589793
      sun $ * 4 (* pi pi)
      s0 $ to-i32 seed
      s1 $ roll s0
      far1 $ + 3 (/ (u32-shr s1 24) 256)
      s2 $ roll s1
      far2 $ + 6 (/ (u32-shr s2 24) 256)
      s3 $ roll s2
      far3 $ + 9 (/ (u32-shr s3 24) 256)
      s4 $ roll s3
      far4 $ + 12 (/ (u32-shr s4 24) 256)
      init0 $ mk-body 0 0 0 sun
      init1 $ mk-body far1 (/ far1 16) (sqrt (/ sun far1)) (/ sun 1000)
      init2 $ mk-body far2 (/ far2 16) (sqrt (/ sun far2)) (/ sun 2000)
      init3 $ mk-body far3 (/ far3 16) (sqrt (/ sun far3)) (/ sun 3000)
      init4 $ mk-body far4 (/ far4 16) (sqrt (/ sun far4)) (/ sun 4000)
    loop
        step 0
        b0 init0
        b1 init1
        b2 init2
        b3 init3
        b4 init4
      if (= step steps)
        let
            ke $ + (kinetic b0) (+ (kinetic b1) (+ (kinetic b2) (+ (kinetic b3) (kinetic b4))))
            pe $ + (potential b0 b1)
              + (potential b0 b2)
                + (potential b0 b3)
                  + (potential b0 b4)
                    + (potential b1 b2)
                      + (potential b1 b3)
                        + (potential b1 b4)
                          + (potential b2 b3)
                            + (potential b2 b4) (potential b3 b4)
            energy $ - ke pe
            ae $ if (< energy 0) (- 0 energy) energy
          to-i32 (floor (+ (* ae 10000000) 0.5))
        let
            p01 $ interact b0 b1
            p02 $ interact (:a p01) b2
            p03 $ interact (:a p02) b3
            p04 $ interact (:a p03) b4
            p12 $ interact (:b p01) (:b p02)
            p13 $ interact (:a p12) (:b p03)
            p14 $ interact (:a p13) (:b p04)
            p23 $ interact (:b p12) (:b p13)
            p24 $ interact (:a p23) (:b p14)
            p34 $ interact (:b p23) (:b p24)
          recur (+ step 1)
            advance (:a p04)
            advance (:a p14)
            advance (:a p24)
            advance (:a p34)
            advance (:b p34)
