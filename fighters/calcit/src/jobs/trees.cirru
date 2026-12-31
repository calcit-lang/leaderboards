ns arena.jobs.trees
  :require
    arena.kit :refer $ to-i32 u32-add u32-mul roll

defenum Tree
  :leaf Number
  :branch Number Tree Tree

defn build (depth x)
  fn-type $ Fn Number Number (-> Tree)
  if (= depth 0) (Tree :leaf x)
    let
        nx $ roll x
        d1 $ - depth 1
      Tree :branch x (build d1 nx) (build d1 (u32-add nx 1))

defn sum-tree (node)
  fn-type $ Fn Tree (-> Number)
  match node
    (:leaf v) v
    (:branch v left right)
      u32-add (bit-xor (u32-mul (sum-tree left) 31) (sum-tree right)) v

defn run (seed depth rounds)
  fn-type $ Fn Number Number Number (-> Number)
  let
      s $ to-i32 seed
      kept $ build depth s
      total $ loop
          r 0
          acc 0
        if (= r rounds) acc
          let
              t $ build depth (u32-add s r)
              v $ sum-tree t
            recur (+ r 1) (u32-add (u32-mul acc 33) v)
    bit-xor total (sum-tree kept)
