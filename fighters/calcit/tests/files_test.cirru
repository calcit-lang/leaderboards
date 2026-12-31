ns arena.tests.files
  :require
    arena.kit :refer $ to-u32
    arena.jobs.files :as job

defn run-test! ()
  fn-type $ Fn (-> Unit) (:features :io)
  assert= (to-u32 (job/run 1 20)) 0x8540c784
  assert= (to-u32 (job/run 9 20)) 0x49280aa7
  assert= (to-u32 (job/run 2026 20)) 0xf8275eee
  , &unit
