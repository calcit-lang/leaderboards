ns arena.jobs.snapshots
  :require
    arena.kit :refer $ to-i32 to-u32 u32-shr roll fold-step

defenum Bst
  :empty
  :node Number Bst Bst

defstruct BuildState
  :versions (Map Number Bst)
  :seed Number

defn bst-insert (node key)
  fn-type $ Fn Bst Number (-> Bst)
  match node
    (:empty) (Bst :node key (Bst :empty) (Bst :empty))
    (:node k left right)
      if (< key k) (Bst :node k (bst-insert left key) right)
        if (> key k) (Bst :node k left (bst-insert right key)) node

defn bst-find-last (start key)
  fn-type $ Fn Bst Number (-> Number)
  loop
      node start
      last-k 0
    if (= last-k key) last-k
      match node
        (:empty) last-k
        (:node k left right)
          if (< key k) (recur left k) (recur right k)

defn run (seed n)
  fn-type $ Fn Number Number (-> Number)
  let
      empty-versions $ {}
      built $ loop
          i 0
          cur $ to-i32 seed
          tree (Bst :empty)
          versions empty-versions
        if (= i n) (BuildState :versions versions :seed cur)
          let
              nx $ roll cur
              tree1 $ bst-insert tree (u32-shr nx 12)
            recur (+ i 1) nx tree1 (assoc versions i tree1)
      versions $ :versions built
      seed2 $ :seed built
    loop
        i 0
        cur seed2
        total 0
      if (= i n) total
        let
            x1 $ roll cur
            idx $ &number:rem (to-u32 x1) n
            x2 $ roll x1
            key $ u32-shr x2 12
            ver $ .unwrap-or (.get versions idx) (Bst :empty)
            last-k $ bst-find-last ver key
          recur (+ i 1) x2 (fold-step total last-k)
