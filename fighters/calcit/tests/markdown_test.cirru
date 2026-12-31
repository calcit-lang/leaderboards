ns arena.tests.markdown
  :require
    arena.kit :refer $ to-u32
    arena.jobs.markdown :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 40)) 0xadd0e289
  assert= (to-u32 (job/run 9 40)) 0xcea4829b
  assert= (to-u32 (job/run 2026 40)) 0x2030048c
  , &unit
