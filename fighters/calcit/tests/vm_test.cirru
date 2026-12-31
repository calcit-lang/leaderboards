ns arena.tests.vm
  :require
    arena.kit :refer $ to-u32
    arena.jobs.vm :as job

defn run-test! ()
  fn-type $ Fn (-> Unit)
  assert= (to-u32 (job/run 1 50)) 0xdda98940
  assert= (to-u32 (job/run 9 50)) 0x7d1037e7
  assert= (to-u32 (job/run 2026 50)) 0x65ab6881
  , &unit
