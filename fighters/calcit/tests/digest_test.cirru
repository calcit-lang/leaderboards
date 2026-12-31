ns arena.tests.digest
  :require
    arena.kit :refer $ to-u32
    arena.jobs.digest :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 100 3)) 0x096af1d8
  assert= (to-u32 (job/run 9 100 3)) 0x26031f4c
  assert= (to-u32 (job/run 2026 100 3)) 0xe3742221
  , &unit
