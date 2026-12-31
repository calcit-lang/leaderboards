ns arena.jobs.squeeze
  :require
    arena.kit :refer $ to-i32 u32-shr roll fnv-step

defstruct Tree (:lefts (List Number)) (:rights (List Number)) (:root Number)
defstruct CodeTable (:bits (List Number)) (:sizes (List Number))
defstruct PackRes (:packed (List Number)) (:total Number)
defstruct HoldState (:hold Number) (:held Number)

defn new-num-buf ()
  fn-type $ Fn (-> (BufList Number))
  &buf-list:new

defn make-filled (n val)
  fn-type $ Fn Number Number (-> (List Number))
  let
      buf $ loop
          i 0
          b $ new-num-buf
        if (= i n) b
          recur (+ i 1) (&buf-list:push b val)
    &buf-list:to-list buf

defn gen-data (seed n)
  fn-type $ Fn Number Number (-> (List Number))
  let
      buf $ loop
          i 0
          cur seed
          b $ new-num-buf
        if (= i n) b
          let
              r1 $ roll cur
              r2 $ roll r1
              v $ u32-shr (bit-and r1 r2) 28
            recur (+ i 1) r2 (&buf-list:push b v)
    &buf-list:to-list buf

defn node-less? (c1 id1 c2 id2)
  fn-type $ Fn Number Number Number Number (-> Bool)
  if (< c1 c2) true
    if (= c1 c2) (< id1 id2) false

defn find-min-idx (active counts ids)
  fn-type $ Fn (List Number) (List Number) (List Number) (-> Number)
  let
      m $ count active
    loop
        i 1
        best 0
      if (= i m) best
        let
            bi $ .unwrap-or (.get active best) 0
            ci $ .unwrap-or (.get active i) 0
            bc $ .unwrap-or (.get counts bi) 0
            bid $ .unwrap-or (.get ids bi) 0
            cc $ .unwrap-or (.get counts ci) 0
            cid $ .unwrap-or (.get ids ci) 0
          if (node-less? cc cid bc bid)
            recur (+ i 1) i
            recur (+ i 1) best

defn remove-at (xs idx)
  fn-type $ Fn (List Number) Number (-> (List Number))
  let
      n $ count xs
      buf $ loop
          i 0
          b $ new-num-buf
        if (= i n) b
          if (not= i idx)
            recur (+ i 1) (&buf-list:push b (.unwrap-or (.get xs i) 0))
            recur (+ i 1) b
    &buf-list:to-list buf

defn plant (data)
  fn-type $ Fn (List Number) (-> Tree)
  let
      n $ count data
      freq0 $ make-filled 256 0
      freq $ loop
          i 0
          f freq0
        if (= i n) f
          let
              b $ .unwrap-or (.get data i) 0
              old $ .unwrap-or (.get f b) 0
            recur (+ i 1) (assoc f b (+ old 1))
      counts-buf $ new-num-buf
      ids-buf $ new-num-buf
      lefts-buf $ new-num-buf
      rights-buf $ new-num-buf
      active-buf $ new-num-buf
      num-leaves $ loop
          b 0
          cnt 0
        if (= b 256) cnt
          let
              c $ .unwrap-or (.get freq b) 0
            if (> c 0)
              do
                &buf-list:push counts-buf c
                &buf-list:push ids-buf b
                &buf-list:push lefts-buf -1
                &buf-list:push rights-buf b
                &buf-list:push active-buf cnt
                recur (+ b 1) (+ cnt 1)
              recur (+ b 1) cnt
    loop
        active $ &buf-list:to-list active-buf
        counts $ &buf-list:to-list counts-buf
        ids $ &buf-list:to-list ids-buf
        lefts $ &buf-list:to-list lefts-buf
        rights $ &buf-list:to-list rights-buf
        next-idx num-leaves
        made 256
      if (<= (count active) 1)
        Tree :lefts lefts :rights rights :root (.unwrap-or (.get active 0) 0)
        let
            pos-a $ find-min-idx active counts ids
            idx-a $ .unwrap-or (.get active pos-a) 0
            active1 $ remove-at active pos-a
            pos-b $ find-min-idx active1 counts ids
            idx-b $ .unwrap-or (.get active1 pos-b) 0
            active2 $ remove-at active1 pos-b
            ca $ .unwrap-or (.get counts idx-a) 0
            cb $ .unwrap-or (.get counts idx-b) 0
          recur
            append active2 next-idx
            append counts (+ ca cb)
            append ids made
            append lefts idx-a
            append rights idx-b
            + next-idx 1
            + made 1

defn build-codes (tree)
  fn-type $ Fn Tree (-> CodeTable)
  let
      lefts (:lefts tree)
      rights (:rights tree)
      cbits0 $ make-filled 256 0
      csizes0 $ make-filled 256 0
      st-node0 $ assoc (make-filled 512 0) 0 (:root tree)
      st-bits0 $ make-filled 512 0
      st-size0 $ make-filled 512 0
    loop
        sp 1
        st-node st-node0
        st-bits st-bits0
        st-size st-size0
        cbits cbits0
        csizes csizes0
      if (= sp 0)
        CodeTable :bits cbits :sizes csizes
        let
            sp1 $ - sp 1
            node $ .unwrap-or (.get st-node sp1) 0
            bits $ .unwrap-or (.get st-bits sp1) 0
            size $ .unwrap-or (.get st-size sp1) 0
            left-idx $ .unwrap-or (.get lefts node) -1
            right-val $ .unwrap-or (.get rights node) 0
          if (>= left-idx 0)
            let
                sp2 $ + sp1 1
                sn1 $ assoc (assoc st-node sp1 left-idx) sp2 right-val
                sb1 $ assoc (assoc st-bits sp1 (bit-shl bits 1)) sp2 (bit-or (bit-shl bits 1) 1)
                ss1 $ assoc (assoc st-size sp1 (+ size 1)) sp2 (+ size 1)
              recur (+ sp1 2) sn1 sb1 ss1 cbits csizes
            recur sp1 st-node st-bits st-size (assoc cbits right-val bits) (assoc csizes right-val size)

defn pack-data (data tbl)
  fn-type $ Fn (List Number) CodeTable (-> PackRes)
  let
      n $ count data
      cbits (:bits tbl)
      csizes (:sizes tbl)
      out $ new-num-buf
    loop
        i 0
        hold 0
        held 0
        total 0
      if (= i n)
        do
          if (> held 0)
            &buf-list:push out (bit-shl hold (- 8 held))
            , out
          PackRes :packed (&buf-list:to-list out) :total total
        let
            b $ .unwrap-or (.get data i) 0
            bits $ .unwrap-or (.get cbits b) 0
            size $ .unwrap-or (.get csizes b) 0
            hold1 $ bit-or (bit-shl hold size) bits
            held1 $ + held size
            total1 $ + total size
            st $ loop
                h hold1
                hd held1
              if (< hd 8)
                HoldState :hold h :held hd
                let
                    nhd $ - hd 8
                    byte-out $ bit-shr h nhd
                    mask $ - (bit-shl 1 nhd) 1
                  &buf-list:push out byte-out
                  recur (bit-and h mask) nhd
          recur (+ i 1) (:hold st) (:held st) total1

defn unpack-data (packed total tree)
  fn-type $ Fn (List Number) Number Tree (-> (List Number))
  let
      lefts (:lefts tree)
      rights (:rights tree)
      root (:root tree)
      buf $ loop
          i 0
          node root
          out $ new-num-buf
        if (= i total) out
          let
              byte-val $ .unwrap-or (.get packed (bit-shr i 3)) 0
              bit $ bit-and (bit-shr byte-val (- 7 (bit-and i 7))) 1
              child $ if (= bit 1)
                .unwrap-or (.get rights node) 0
                .unwrap-or (.get lefts node) 0
              c-left $ .unwrap-or (.get lefts child) -1
            if (< c-left 0)
              recur (+ i 1) root (&buf-list:push out (.unwrap-or (.get rights child) 0))
              recur (+ i 1) child out
    &buf-list:to-list buf

defn lists-equal? (a b)
  fn-type $ Fn (List Number) (List Number) (-> Bool)
  let
      na $ count a
      nb $ count b
    if (not= na nb) false
      loop
          i 0
        if (= i na) true
          if (= (.unwrap-or (.get a i) -1) (.unwrap-or (.get b i) -2))
            recur (+ i 1)
            , false

defn fnv-bytes (xs)
  fn-type $ Fn (List Number) (-> Number)
  let
      n $ count xs
    loop
        i 0
        h $ to-i32 2166136261
      if (= i n) h
        recur (+ i 1) (fnv-step h (.unwrap-or (.get xs i) 0))

defn run (seed n)
  fn-type $ Fn Number Number (-> Number)
  let
      data $ gen-data (to-i32 seed) n
      tree $ plant data
      tbl $ build-codes tree
      packed-res $ pack-data data tbl
      packed (:packed packed-res)
      total (:total packed-res)
      unpacked $ unpack-data packed total tree
    if (lists-equal? unpacked data)
      bit-xor (fnv-bytes packed) (to-i32 total)
      , 0
