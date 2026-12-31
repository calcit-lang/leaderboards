ns arena.tests.trees
  :require
    arena.kit :refer $ to-u32
    arena.jobs.trees :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 4 2)) 0x1675ebf7
  assert= (to-u32 (job/run 9 4 2)) 0x176ad8af
  assert= (to-u32 (job/run 2026 4 2)) 0xa72148fc
  , &unit
