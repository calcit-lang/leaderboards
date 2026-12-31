ns arena.jobs.json
  :require
    arena.kit :refer $ to-i32 u32-add u32-shr roll roll-word fold-step

defstruct TagsResult (:seed Number) (:tags (List JsonValue))

defn roll-tags (seed k)
  fn-type $ Fn Number Number (-> TagsResult)
  let
      buf $ &buf-list:new
    loop
        i 0
        x seed
      if (= i k) (TagsResult :seed x :tags (&buf-list:to-list buf))
        let
            rw $ roll-word x
          &buf-list:push buf (JsonValue :string (:word rw))
          recur (+ i 1) (:seed rw)

defn build-people (seed n)
  fn-type $ Fn Number Number (-> JsonValue)
  let
      buf $ &buf-list:new
    loop
        i 0
        x $ to-i32 seed
      if (= i n) (JsonValue :array (&buf-list:to-list buf))
        let
            rw $ roll-word x
            x1 $ roll (:seed rw)
            score $ u32-shr x1 12
            x2 $ roll x1
            good $ = (u32-shr x2 31) 1
            x3 $ roll x2
            ntags $ u32-shr x3 30
            tr $ roll-tags x3 ntags
            obj $ {}
              |id $ JsonValue :number i
              |name $ JsonValue :string (:word rw)
              |score $ JsonValue :number score
              |good $ JsonValue :bool good
              |tags $ JsonValue :array (:tags tr)
          &buf-list:push buf (JsonValue :object obj)
          recur (+ i 1) (:seed tr)

defn json-num (m key)
  fn-type $ Fn (Map String JsonValue) String (-> Number)
  match (.get m key)
    (:some v)
      match v
        (:number n) n
        _ 0
    (:none) 0

defn json-str-len (m key)
  fn-type $ Fn (Map String JsonValue) String (-> Number)
  match (.get m key)
    (:some v)
      match v
        (:string s) (count s)
        _ 0
    (:none) 0

defn json-arr-len (m key)
  fn-type $ Fn (Map String JsonValue) String (-> Number)
  match (.get m key)
    (:some v)
      match v
        (:array xs) (count xs)
        _ 0
    (:none) 0

defn json-bool (m key)
  fn-type $ Fn (Map String JsonValue) String (-> Bool)
  match (.get m key)
    (:some v)
      match v
        (:bool b) b
        _ false
    (:none) false

defn run (seed n)
  fn-type $ Fn Number Number (-> Number)
  let
      text $ .to-json (build-people seed n)
    match (json:parse text)
      (:err _e) 0
      (:ok parsed)
        match parsed
          (:array items)
            let
                len $ count items
              loop
                  i 0
                  total 0
                if (= i len) total
                  match (.get items i)
                    (:some item)
                      match item
                        (:object m)
                          let
                              id $ to-i32 (json-num m |id)
                              name-len $ json-str-len m |name
                              tags-len $ json-arr-len m |tags
                              t1 $ u32-add (fold-step total id) (+ name-len tags-len)
                              t2 $ if (json-bool m |good)
                                u32-add t1 (to-i32 (json-num m |score))
                                , t1
                            recur (+ i 1) t2
                        _ (recur (+ i 1) total)
                    (:none) total
          _ 0
