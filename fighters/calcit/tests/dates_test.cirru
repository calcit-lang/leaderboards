ns arena.tests.dates
  :require
    arena.kit :refer $ to-u32
    arena.jobs.dates :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 20)) 0xcf77366d
  assert= (to-u32 (job/run 9 20)) 0x10e41e19
  assert= (to-u32 (job/run 2026 20)) 0x02a64521
  , &unit
