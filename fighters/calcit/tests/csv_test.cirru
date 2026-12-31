ns arena.tests.csv
  :require
    arena.kit :refer $ to-u32
    arena.jobs.csv :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 20)) 0x1ab336bb
  assert= (to-u32 (job/run 9 20)) 0x0bbafe57
  assert= (to-u32 (job/run 2026 20)) 0x17b9509d
  , &unit
