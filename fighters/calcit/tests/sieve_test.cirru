ns arena.tests.sieve
  :require
    arena.kit :refer $ to-u32
    arena.jobs.sieve :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 1000)) 0x0e64703d
  assert= (to-u32 (job/run 9 1000)) 0xbe299b54
  assert= (to-u32 (job/run 2026 1000)) 0x6be20e43
  , &unit
