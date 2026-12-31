ns arena.jobs.markdown
  :require
    arena.kit :refer $ to-i32 u32-shr roll roll-word RolledWord fnv-step

defn new-str-buf ()
  fn-type $ Fn (-> (BufList String))
  &buf-list:new

defn phrase (seed)
  fn-type $ Fn Number (-> RolledWord)
  let
      s1 $ roll seed
      n $ + 3 (u32-shr s1 29)
      buf $ new-str-buf
    loop
        i 0
        cur s1
      if (= i n)
        RolledWord :seed cur :word (.join-string (&buf-list:to-list buf) "| ")
        let
            s2 $ roll cur
            dress $ u32-shr s2 28
          cond
            (= dress 0)
              let
                  rw $ roll-word s2
                &buf-list:push buf (str |** (:word rw) |**)
                recur (+ i 1) (:seed rw)
            (= dress 1)
              let
                  rw $ roll-word s2
                &buf-list:push buf (str |` (:word rw) |`)
                recur (+ i 1) (:seed rw)
            (= dress 2)
              do
                &buf-list:push buf |<
                recur (+ i 1) s2
            (= dress 3)
              do
                &buf-list:push buf |&
                recur (+ i 1) s2
            true
              let
                  rw $ roll-word s2
                &buf-list:push buf (:word rw)
                recur (+ i 1) (:seed rw)

defn document (seed blocks)
  fn-type $ Fn Number Number (-> String)
  let
      buf $ new-str-buf
    loop
        i 0
        cur seed
      if (= i blocks)
        .join-string (&buf-list:to-list buf) &newline
        let
            s1 $ roll cur
            kind $ u32-shr s1 29
          cond
            (= kind 0)
              let
                  s2 $ roll s1
                  lvl $ + 1 (&number:rem (u32-shr s2 30) 3)
                  hashes $ cond
                    (= lvl 1) "|# "
                    (= lvl 2) "|## "
                    true "|### "
                  rw $ phrase s2
                &buf-list:push buf (str hashes (:word rw))
                recur (+ i 1) (:seed rw)
            (< kind 4)
              let
                  rw $ phrase s1
                &buf-list:push buf (str "|- " (:word rw))
                recur (+ i 1) (:seed rw)
            (= kind 4)
              do
                &buf-list:push buf |
                recur (+ i 1) s1
            true
              let
                  rw $ phrase s1
                &buf-list:push buf (:word rw)
                recur (+ i 1) (:seed rw)

defn inline-from (text start)
  fn-type $ Fn String Number (-> String)
  let
      chars $ split text |
      n $ count chars
      buf $ new-str-buf
    loop
        at start
        bold false
        code false
      if (>= at n)
        .join-string (&buf-list:to-list buf) |
        let
            c $ .unwrap-or (.get chars at) |
          cond
            (and (= c |*) (< (+ at 1) n) (= (.unwrap-or (.get chars (+ at 1)) |) |*))
              let
                  nb $ not bold
                &buf-list:push buf (if nb |<b> |</b>)
                recur (+ at 2) nb code
            (= c |`)
              let
                  nc $ not code
                &buf-list:push buf (if nc |<code> |</code>)
                recur (+ at 1) bold nc
            (= c |<)
              do
                &buf-list:push buf |&lt;
                recur (+ at 1) bold code
            (= c |&)
              do
                &buf-list:push buf |&amp;
                recur (+ at 1) bold code
            true
              do
                &buf-list:push buf c
                recur (+ at 1) bold code

defn render (text)
  fn-type $ Fn String (-> String)
  let
      lines $ split-lines text
      n $ count lines
      buf $ new-str-buf
      nl &newline
    loop
        i 0
        listed false
      if (= i n)
        do
          if listed
            &buf-list:push buf (str |</ul> nl)
            , &unit
          .join-string (&buf-list:to-list buf) |
        let
            line $ .unwrap-or (.get lines i) |
            item $ starts-with? line "|- "
            _ $ if (not= item listed)
              &buf-list:push buf (if item (str |<ul> nl) (str |</ul> nl))
              , buf
          cond
            item
              do
                &buf-list:push buf (str |<li> (inline-from line 2) |</li> nl)
                recur (+ i 1) item
            (starts-with? line |#)
              let
                  lvl $ cond
                    (starts-with? line "|### ")
                      , 3
                    (starts-with? line "|## ")
                      , 2
                    true 1
                &buf-list:push buf (str |<h lvl |> (inline-from line (+ lvl 1)) |</h lvl |> nl)
                recur (+ i 1) item
            (not= line |)
              do
                &buf-list:push buf (str |<p> (inline-from line 0) |</p> nl)
                recur (+ i 1) item
            true
              recur (+ i 1) item

defn fnv-short (h s)
  fn-type $ Fn Number String (-> Number)
  let
      chars $ split s |
      n $ count chars
    loop
        i 0
        acc h
      if (= i n) acc
        let
            ch $ .unwrap-or (.get chars i) |
          recur (+ i 1) (fnv-step acc (get-char-code ch))

defn fnv-str-fast (s)
  fn-type $ Fn String (-> Number)
  let
      lines $ split-lines s
      n $ count lines
      trailing $ ends-with? s &newline
    loop
        i 0
        h $ to-i32 2166136261
      if (= i n) h
        let
            line $ .unwrap-or (.get lines i) |
            h1 $ fnv-short h line
          if (or (< (+ i 1) n) trailing)
            recur (+ i 1) (fnv-step h1 10)
            , h1

defn run (seed blocks)
  fn-type $ Fn Number Number (-> Number)
  let
      doc $ document (to-i32 seed) blocks
      html $ render doc
    fnv-str-fast html
