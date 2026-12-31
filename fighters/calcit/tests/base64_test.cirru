ns arena.tests.base64
  :require
    arena.kit :refer $ to-u32
    arena.jobs.base64 :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 100)) 0x591991d7
  assert= (to-u32 (job/run 9 100)) 0xf282c169
  assert= (to-u32 (job/run 2026 100)) 0x0cf7e580
  , &unit
