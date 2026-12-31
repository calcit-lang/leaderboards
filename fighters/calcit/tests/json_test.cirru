ns arena.tests.json
  :require
    arena.kit :refer $ to-u32
    arena.jobs.json :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 20)) 0xf791ede3
  assert= (to-u32 (job/run 9 20)) 0x3b2fa895
  assert= (to-u32 (job/run 2026 20)) 0x23ed4cba
  , &unit
