ns arena.jobs.bigint
  :require
    arena.kit :refer $ to-u32 roll fnv-str fold-step
    calcit.std.bigint :as bi

defstruct ProdResult (:seed Number) (:val bi/BigInt)

defn product (seed n)
  fn-type $ Fn Number Number (-> ProdResult)
  loop
      i 0
      x seed
      acc bi/one
    if (= i n) (ProdResult :seed x :val acc)
      let
          nx $ roll x
          factor $ to-u32 (bit-or nx 1)
        recur (+ i 1) nx (bi/mul-small acc factor)

defn run (seed n rounds)
  fn-type $ Fn Number Number Number (-> Number)
  loop
      r 0
      x $ bit-or seed 0
      total 0
    if (= r rounds) total
      let
          pa $ product x n
          pb $ product (:seed pa) n
          b1 $ bi/add (:val pb) bi/one
          prod $ bi/mul (:val pa) b1
          h $ fnv-str (bi/to-string prod)
        recur (+ r 1) (:seed pb) (fold-step total h)
