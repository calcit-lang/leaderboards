ns arena.tests.matrix
  :require
    arena.kit :refer $ to-u32
    arena.jobs.matrix :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 8)) 0x1937b450
  assert= (to-u32 (job/run 9 8)) 0x3716b440
  assert= (to-u32 (job/run 2026 8)) 0x26c7cb53
  , &unit
