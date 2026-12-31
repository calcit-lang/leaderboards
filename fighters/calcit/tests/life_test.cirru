ns arena.tests.life
  :require
    arena.kit :refer $ to-u32
    arena.jobs.life :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 16 4)) 0x63ecb126
  assert= (to-u32 (job/run 9 16 4)) 0x0d6b5feb
  assert= (to-u32 (job/run 2026 16 4)) 0xcf00c721
  , &unit
