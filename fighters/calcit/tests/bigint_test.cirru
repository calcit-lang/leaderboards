ns arena.tests.bigint
  :require
    arena.kit :refer $ to-u32
    arena.jobs.bigint :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 5 2)) 0xb8b10f3d
  assert= (to-u32 (job/run 9 5 2)) 0x0821646c
  assert= (to-u32 (job/run 2026 5 2)) 0x9079bbb2
  , &unit
