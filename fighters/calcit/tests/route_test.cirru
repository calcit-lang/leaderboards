ns arena.tests.route
  :require
    arena.kit :refer $ to-u32
    arena.jobs.route :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 50)) 0x0121baa8
  assert= (to-u32 (job/run 9 50)) 0x40d3c8e8
  assert= (to-u32 (job/run 2026 50)) 0x5f766293
  , &unit
