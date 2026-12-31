ns arena.tests.nbody
  :require
    arena.kit :refer $ to-u32
    arena.jobs.nbody :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 10)) 0x00347cb1
  assert= (to-u32 (job/run 9 10)) 0x0034cda5
  assert= (to-u32 (job/run 2026 10)) 0x0037d10c
  , &unit
