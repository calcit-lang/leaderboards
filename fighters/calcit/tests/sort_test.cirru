ns arena.tests.sort
  :require
    arena.kit :refer $ to-u32
    arena.jobs.sort :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 100)) 0x4469fb69
  assert= (to-u32 (job/run 9 100)) 0xf1ab87d8
  assert= (to-u32 (job/run 2026 100)) 0xd0eca2f6
  , &unit
