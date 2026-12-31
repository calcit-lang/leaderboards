ns arena.tests.words
  :require
    arena.kit :refer $ to-u32
    arena.jobs.words :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 100)) 0x2cf3dbba
  assert= (to-u32 (job/run 9 100)) 0xb3284208
  assert= (to-u32 (job/run 2026 100)) 0xd96834a6
  , &unit
