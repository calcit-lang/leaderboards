ns arena.tests.squeeze
  :require
    arena.kit :refer $ to-u32
    arena.jobs.squeeze :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 200)) 0x49bb9b88
  assert= (to-u32 (job/run 9 200)) 0x5bc7375a
  assert= (to-u32 (job/run 2026 200)) 0x42df79ba
  , &unit
