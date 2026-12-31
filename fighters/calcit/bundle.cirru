{} (:package |bundle)
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'bundle.main/main!) (:mode :native) (:reload-fn 'bundle.main/reload!)
      :feature-policy $ {}
      :modules $ []
      :type-slots $ {}
  :files $ {} $ 'bundle.main
    %{} 'FileEntry
      :defs $ {}
        'CodeEntry $ %{} 'CodeEntry (:doc |) (:examples $ []) (:schema $ quote Dynamic)
          :code $ quote $ defstruct CodeEntry (:doc String) (:code CirruQuote) (:examples (List CirruQuote))
        'FileEntry $ %{} 'CodeEntry (:doc |) (:examples $ []) (:schema $ quote Dynamic)
          :code $ quote $ defstruct FileEntry (:ns CodeEntry) (:defs (Map String CodeEntry))
        'ParsedFile $ %{} 'CodeEntry (:doc |) (:examples $ []) (:schema $ quote Dynamic)
          :code $ quote $ defstruct ParsedFile (:name String) (:entry FileEntry)
        'mk $ %{} 'CodeEntry (:doc |) (:examples $ []) (:schema $ quote $ Fn CirruQuote (-> CodeEntry))
          :code $ quote $ defn mk (form)
            CodeEntry :doc | :code form :examples $ []
        'parse-cirru-file $ %{} 'CodeEntry (:doc |) (:examples $ []) (:schema $ quote $ Fn String (-> ParsedFile))
          :code $ quote $ defn parse-cirru-file (text)
            let
                p $ parse-cirru text
                items $ &cirru-quote:to-list p
                forms $ map (range $ count items) (fn (i) (&cirru-nth p i))
                ns-form $ .unwrap (first forms)
                ns-name $ .unwrap (.leaf-text (&cirru-nth ns-form 1))
                defs $ foldl (rest forms) ({})
                  fn (acc form)
                    assoc acc (.unwrap (.leaf-text (&cirru-nth form 1))) (mk form)
              ParsedFile :name ns-name :entry (FileEntry :ns (mk ns-form) :defs defs)
        'main! $ %{} 'CodeEntry (:doc |) (:examples $ []) (:schema $ quote $ Fn (-> Unit) (:features :io))
          :code $ quote $ defn main! ()
            let
                src-paths $ filter (read-dir |src true) (fn (p) (ends-with? p |.cirru))
                test-paths $ if (.exists? (fs:path |tests))
                  filter (read-dir |tests true) (fn (p) (ends-with? p |.cirru))
                  []
                all-paths $ concat src-paths test-paths
                files0 $ foldl all-paths ({})
                  fn (acc path)
                    let ((pf $ parse-cirru-file $ read-file path))
                      assoc acc (:name pf) (:entry pf)
                test-nss $ map test-paths
                  fn (path)
                    :name $ parse-cirru-file (read-file path)
                req-lines $ map test-nss
                  fn (n) (str "|    " n "| :as t-" (.unwrap-or (last $ split n |.) |t))
                call-lines $ map test-nss
                  fn (n) (str "|  t-" (.unwrap-or (last $ split n |.) |t) "|/run-test!")
                nl &newline
                test-src $ str
                  if (empty? req-lines) "|ns arena.test-runner" (str "|ns arena.test-runner" nl "|  :require" nl (.join-string req-lines nl))
                  , nl "|defn main! ()" nl "|  fn-type $ Fn (-> Unit) (:features :io)" nl
                  if (empty? call-lines) "|  , &unit" (str (.join-string call-lines nl) nl "|  , &unit")
                  , nl "|defn reload! ()" nl "|  fn-type $ Fn (-> Unit)" nl "|  , &unit" nl
                files $ let ((pf $ parse-cirru-file test-src))
                  assoc files0 (:name pf) (:entry pf)
                mods $ let ((root (cwd)))
                  [] (str root |/.calcit/modules/calcit.std/calcit.cirru) (str root |/.calcit/modules/calcit-regex/calcit.cirru)
                snap $ {}
                  :package |arena
                  :entries $ {}
                    :default $ {} (:description |) (:init-fn 'arena.main/main!) (:mode :native) (:reload-fn 'arena.main/reload!)
                      :feature-policy $ {}
                      :modules mods
                      :type-slots $ {}
                    :test $ {} (:description |) (:init-fn 'arena.test-runner/main!) (:mode :native) (:reload-fn 'arena.test-runner/reload!)
                      :feature-policy $ {}
                      :modules mods
                      :type-slots $ {}
                  :files files
              .create-dir-all! $ fs:path |build
              write-file |build/calcit.cirru $ format-cirru-edn snap
              , &unit
        'reload! $ %{} 'CodeEntry (:doc |) (:examples $ []) (:schema $ quote $ Fn (-> Unit))
          :code $ quote $ defn reload! () &unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns bundle.main
