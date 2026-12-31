ns arena.tests.mix
  :require
    arena.kit :refer $ to-u32
    arena.jobs.mix :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 50)) 0x18d7f22c
  assert= (to-u32 (job/run 9 50)) 0xa3033a3c
  assert= (to-u32 (job/run 2026 50)) 0x8ba33c0d
  , &unit
