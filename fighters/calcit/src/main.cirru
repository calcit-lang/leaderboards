ns arena.main
  :require
    arena.kit :refer $ u32-hex parse-int
    arena.jobs.mix :as mix
    arena.jobs.nbody :as nbody
    arena.jobs.matrix :as matrix
    arena.jobs.sieve :as sieve
    arena.jobs.sort :as sort
    arena.jobs.words :as words
    arena.jobs.route :as route
    arena.jobs.life :as life
    arena.jobs.trees :as trees
    arena.jobs.shapes :as shapes
    arena.jobs.lru :as lru
    arena.jobs.snapshots :as snapshots
    arena.jobs.parse :as parse
    arena.jobs.vm :as vm
    arena.jobs.markdown :as markdown
    arena.jobs.squeeze :as squeeze
    arena.jobs.regex :as regex
    arena.jobs.bigint :as bigint
    arena.jobs.json :as json
    arena.jobs.digest :as digest
    arena.jobs.csv :as csv
    arena.jobs.base64 :as base64
    arena.jobs.dates :as dates
    arena.jobs.files :as files

defn dispatch (line)
  fn-type $ Fn String (-> Number) (:features :io)
  let
      parts $ split (trim line) "| "
      job $ .unwrap-or (.get parts 0) |
      a $ parse-int (.unwrap-or (.get parts 1) |0)
      b $ parse-int (.unwrap-or (.get parts 2) |0)
      c $ parse-int (.unwrap-or (.get parts 3) |0)
    cond
      (= job |mix) (mix/run a b)
      (= job |nbody) (nbody/run a b)
      (= job |matrix) (matrix/run a b)
      (= job |sieve) (sieve/run a b)
      (= job |sort) (sort/run a b)
      (= job |words) (words/run a b)
      (= job |route) (route/run a b)
      (= job |life) (life/run a b c)
      (= job |trees) (trees/run a b c)
      (= job |shapes) (shapes/run a b)
      (= job |lru) (lru/run a b c)
      (= job |snapshots) (snapshots/run a b)
      (= job |parse) (parse/run a b c)
      (= job |vm) (vm/run a b)
      (= job |markdown) (markdown/run a b)
      (= job |squeeze) (squeeze/run a b)
      (= job |regex) (regex/run a b)
      (= job |bigint) (bigint/run a b c)
      (= job |json) (json/run a b)
      (= job |digest) (digest/run a b c)
      (= job |csv) (csv/run a b)
      (= job |base64) (base64/run a b)
      (= job |dates) (dates/run a b)
      (= job |files) (files/run a b)
      true 0

defn main! ()
  fn-type $ Fn (-> Unit) (:features :io)
  loop ()
    match (read-stdin-line)
      (:none) &unit
      (:some line)
        do
          if (not $ blank? line)
            println $ u32-hex (dispatch line)
          recur

defn reload! ()
  fn-type $ Fn (-> Unit)
  , &unit
