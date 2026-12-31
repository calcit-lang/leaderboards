ns arena.tests.shapes
  :require
    arena.kit :refer $ to-u32
    arena.jobs.shapes :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 2000)) 0xe1c9c808
  assert= (to-u32 (job/run 9 2000)) 0xf7de4a34
  assert= (to-u32 (job/run 2026 2000)) 0x76c67dff
  , &unit
