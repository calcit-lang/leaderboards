ns arena.tests.regex
  :require
    arena.kit :refer $ to-u32
    arena.jobs.regex :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 50)) 0x87205c18
  assert= (to-u32 (job/run 9 50)) 0x6b5d1a4e
  assert= (to-u32 (job/run 2026 50)) 0x09eb6b7f
  , &unit
