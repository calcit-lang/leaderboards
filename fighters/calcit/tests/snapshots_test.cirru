ns arena.tests.snapshots
  :require
    arena.kit :refer $ to-u32
    arena.jobs.snapshots :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 50)) 0xe171b969
  assert= (to-u32 (job/run 9 50)) 0x099ec980
  assert= (to-u32 (job/run 2026 50)) 0x1c7081bd
  , &unit
