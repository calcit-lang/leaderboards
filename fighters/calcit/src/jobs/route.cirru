ns arena.jobs.route
  :require
    arena.kit :refer $ to-i32 to-u32 u32-shr roll fold-step

defenum Heap
  :empty
  :node Number Number Number Heap Heap

defn heap-rank (h)
  fn-type $ Fn Heap (-> Number)
  match h
    (:empty) 0
    (:node r _ _ _ _) r

defn make-node (far at a b)
  fn-type $ Fn Number Number Heap Heap (-> Heap)
  let
      ra $ heap-rank a
      rb $ heap-rank b
    if (>= ra rb)
      Heap :node (+ rb 1) far at a b
      Heap :node (+ ra 1) far at b a

defn heap-merge (a b)
  fn-type $ Fn Heap Heap (-> Heap)
  match a
    (:empty) b
    (:node _ fa ata la ra)
      match b
        (:empty) a
        (:node _ fb atb lb rb)
          if (<= fa fb)
            make-node fa ata la (heap-merge ra b)
            make-node fb atb lb (heap-merge rb a)

defn heap-push (h far at)
  fn-type $ Fn Heap Number Number (-> Heap)
  heap-merge h (Heap :node 1 far at (Heap :empty) (Heap :empty))

defn build-roads (seed n)
  fn-type $ Fn Number Number (-> (List Number))
  let
      buf $ &buf-list:new
      _ $ loop
          i 0
          s seed
        if (= i n) &unit
          let
              s1 $ roll s
              t1 $ &number:rem (to-u32 s1) n
              s2 $ roll s1
              c1 $ + 1 (u32-shr s2 24)
              s3 $ roll s2
              t2 $ &number:rem (to-u32 s3) n
              s4 $ roll s3
              c2 $ + 1 (u32-shr s4 24)
              s5 $ roll s4
              t3 $ &number:rem (to-u32 s5) n
              s6 $ roll s5
              c3 $ + 1 (u32-shr s6 24)
              s7 $ roll s6
              t4 $ &number:rem (to-u32 s7) n
              s8 $ roll s7
              c4 $ + 1 (u32-shr s8 24)
              t5 $ &number:rem (+ i 1) n
            &buf-list:push buf t1
            &buf-list:push buf c1
            &buf-list:push buf t2
            &buf-list:push buf c2
            &buf-list:push buf t3
            &buf-list:push buf c3
            &buf-list:push buf t4
            &buf-list:push buf c4
            &buf-list:push buf t5
            &buf-list:push buf 200
            recur (+ i 1) s8
    &buf-list:to-list buf

defstruct RelaxOut (:best (Map Number Number)) (:q Heap)

defn relax-edge (best q far to cost)
  fn-type $ Fn (Map Number Number) Heap Number Number Number (-> RelaxOut)
  let
      nd $ + far cost
      cur $ .unwrap-or (.get best to) 1000000000000
    if (< nd cur)
      RelaxOut :best (assoc best to nd) :q (heap-push q nd to)
      RelaxOut :best best :q q

defn run (seed n)
  fn-type $ Fn Number Number (-> Number)
  let
      roads $ build-roads (to-i32 seed) n
      init-best $ assoc ({}) 0 0
      init-q $ Heap :node 1 0 0 (Heap :empty) (Heap :empty)
      final-best $ loop
          best init-best
          q init-q
        match q
          (:empty) best
          (:node _ far at l r)
            let
                q1 $ heap-merge l r
                cur $ .unwrap-or (.get best at) 1000000000000
              if (> far cur)
                recur best q1
                let
                    base $ * at 10
                    r0 $ relax-edge best q1 far (.unwrap-or (.get roads base) 0) (.unwrap-or (.get roads (+ base 1)) 0)
                    r1 $ relax-edge (:best r0) (:q r0) far (.unwrap-or (.get roads (+ base 2)) 0) (.unwrap-or (.get roads (+ base 3)) 0)
                    r2 $ relax-edge (:best r1) (:q r1) far (.unwrap-or (.get roads (+ base 4)) 0) (.unwrap-or (.get roads (+ base 5)) 0)
                    r3 $ relax-edge (:best r2) (:q r2) far (.unwrap-or (.get roads (+ base 6)) 0) (.unwrap-or (.get roads (+ base 7)) 0)
                    r4 $ relax-edge (:best r3) (:q r3) far (.unwrap-or (.get roads (+ base 8)) 0) (.unwrap-or (.get roads (+ base 9)) 0)
                  recur (:best r4) (:q r4)
    loop
        i 0
        total 0
      if (= i n) total
        let
            d $ .unwrap-or (.get final-best i) 0
          recur (+ i 1) (fold-step total (to-i32 d))
