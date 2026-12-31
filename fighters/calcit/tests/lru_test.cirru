ns arena.tests.lru
  :require
    arena.kit :refer $ to-u32
    arena.jobs.lru :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 10 200)) 0xf352ff62
  assert= (to-u32 (job/run 9 10 200)) 0x8b90ff8e
  assert= (to-u32 (job/run 2026 10 200)) 0x72c6d165
  , &unit
