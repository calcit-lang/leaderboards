ns arena.tests.parse
  :require
    arena.kit :refer $ to-u32
    arena.jobs.parse :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 50 2)) 0x918887bd
  assert= (to-u32 (job/run 9 50 2)) 0x2f8d9551
  assert= (to-u32 (job/run 2026 50 2)) 0x8cbe556f
  , &unit
