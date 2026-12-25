(ns pneumo.sim
  (:require [pneumo.zipper :as pz]
            [clojure.zip :as z]
            [clojure.string :as str]))

(defn resolve-station-path
  "Returns {:loc loc :path-nodes nodes} for the station id, or nil if not found."
  [zloc station-id]
  (when-let [target (pz/find-station zloc station-id)]
    {:loc target
     :path-nodes (pz/path-nodes target)}))

(defn tube-network-map-lines
  "Returns a printable ASCII rendering of the network, marking path if given.
   path-ids is a set of node IDs traversed by the canister up to the current step."
  [zloc path-ids]
  (letfn [(render [loc prefix]
            (let [meta (pz/node-meta loc)
                  id (:id meta)
                  type (str (or (name (:type meta)) "?"))
                  pres (if-let [p (:pressure meta)] (format "%.1f" p) "-")
                  here? (contains? path-ids id)
                  mark (cond
                         here? "●"
                         (= (:type meta) :booster) "+"
                         (= (:type meta) :station) "▣"
                         (= (:type meta) :junction) "╬"
                         (= (:type meta) :depot) "◎"
                         :else "•")
                  label (str mark " " id " [" type ", " pres "]")]
              (cons (str prefix label)
                    (if (z/branch? loc)
                      (let [children (z/children loc)
                            n (count children)]
                        (mapcat-indexed
                         (fn [i child]
                           (let [last? (= i (dec n))
                                 child-loc (z/down loc)]
                             (render (nth (iterate z/right child-loc) i)
                                     (str prefix (if last? "    " "│   ")))))
                         children))
                      []))))]
    (render zloc "")))

(defn print-network-map
  "Prints the tube network as ASCII tree with the current canister path highlighted."
  [zloc path-ids]
  (doseq [line (tube-network-map-lines zloc path-ids)]
    (println line)))

(defn tracer-animation
  "Animates canister movement step-by-step along the tube path in the terminal.
   Steps through each node on the resolved path, printing the network with the canister.
   Returns true if successful, else false."
  [network origin-id dest-id & [{:keys [delay-ms]}]]
  (let [zloc (pz/network-zip network)
        resolve-path
        (fn [from-id to-id]
          (let [start (pz/find-station zloc from-id)
                end (pz/find-station zloc to-id)]
            (cond
              (nil? start) {:error (str "Origin station not found: " from-id)}
              (nil? end)   {:error (str "Destination station not found: " to-id)}
              :else
              (let [start-path (pz/path-nodes start)
                    end-path   (pz/path-nodes end)
                    ; Find LCA
                    lca-len (count (take-while #(= (:id (pz/node-header %1))
                                                   (:id (pz/node-header %2)))
                                              start-path end-path))
                    up-path (reverse (drop lca-len start-path))
                    down-path (drop lca-len end-path)
                    full-path (concat (map #(pz/node-header %) (take lca-len start-path))
                                      (map #(pz/node-header %) up-path)
                                      (map #(pz/node-header %) down-path))]
                {:path (mapv :id full-path)}))))]
    (let [{:keys [path error]} (resolve-path origin-id dest-id)
          delay (or delay-ms 350)]
      (cond
        error
        (do (println error) false)

        (not (seq path))
        (do (println "No path found between stations.") false)

        :else
        (do
          (println (format "Tracing canister: %s → %s" origin-id dest-id))
          (doseq [i (range 1 (inc (count path)))]
            (let [ids (set (take i path))]
              (print "\u001b[H\u001b[2J") ; clear screen (ANSI)
              (print-network-map zloc ids)
              (Thread/sleep delay)))
          (println "Delivery complete.\n")
          true)))))

(defn trace-delivery!
  "Public entry: run a canister trace from origin-id to dest-id.
   :animate? = true for step animation, false for direct print."
  [network origin-id dest-id {:keys [animate? delay-ms] :or {animate? true delay-ms 350}}]
  (let [zloc (pz/network-zip network)
        resolved (resolve-station-path zloc dest-id)]
    (cond
      (not resolved)
      (do (println (str "Destination station not found: " dest-id)) false)
      :else
      (let [path-ids (mapv #(-> % pz/node-header :id) (:path-nodes resolved))]
        (if animate?
          (tracer-animation network origin-id dest-id {:delay-ms delay-ms})
          (do
            (print-network-map zloc (set path-ids))
            (println "Delivery (fast view) complete.\n")
            true))))))
