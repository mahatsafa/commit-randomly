(ns pneumo.diff
  (:require [clojure.zip :as z]
            [pneumo.zipper :as pz]
            [clojure.edn :as edn]))

(defn node-sig
  "Returns a comparable signature for a node: [id type] or the whole map."
  [node]
  (let [m (pz/node-header node)]
    [(get m :id) (get m :type)]))

(defn tree-diff
  "Recursively computes a diff between two tube networks as zipper node data.
   Returns a vector of {:op :add/:remove/:replace, :path [ids...], :node n}."
  ([old-tree new-tree]
   (tree-diff [] old-tree new-tree))
  ([path old-node new-node]
   (let [old-header (pz/node-header old-node)
         new-header (pz/node-header new-node)
         old-children (if (pz/network-branch? old-node) (rest old-node) [])
         new-children (if (pz/network-branch? new-node) (rest new-node) [])]
     (cond
       (and (nil? old-node) (nil? new-node))
       []

       (nil? old-node)
       [{:op :add :path path :node new-node}]

       (nil? new-node)
       [{:op :remove :path path :node old-node}]

       (not= (node-sig old-node) (node-sig new-node))
       [{:op :replace :path path :node new-node}]

       (not= old-header new-header)
       [{:op :replace :path path :node new-node}]

       :else
       (let [n (max (count old-children) (count new-children))]
         (mapcat
          (fn [i]
            (let [oldc (nth old-children i nil)
                  newc (nth new-children i nil)
                  child-id (or (some-> oldc pz/node-header :id)
                               (some-> newc pz/node-header :id)
                               i)
                  new-path (conj path child-id)]
              (tree-diff new-path oldc newc)))
          (range n)))))))

(defn diff->clj-transform
  "Given a diff vector, emit Clojure code (as data) expressing the transformation."
  [diffs]
  (->> diffs
       (map (fn [{:keys [op path node]}]
              (case op
                :add
                `(pneumo.zipper/append-child-node
                  (pneumo.zipper/network-zip *network-root*)
                  '~node)

                :remove
                `(pneumo.zipper/remove-node
                  (-> (pneumo.zipper/network-zip *network-root*)
                      ~@(for [id path]
                          `(pneumo.diff/find-by-id ~id))))

                :replace
                `(pneumo.zipper/replace-node
                  (-> (pneumo.zipper/network-zip *network-root*)
                      ~@(for [id path]
                          `(pneumo.diff/find-by-id ~id)))
                  '~node)

                ; fallback
                `(comment unknown-op ~op ~path)))))
       vec))

(defn find-by-id
  "Navigate zipper down a path of IDs. For use in generated code."
  [zloc id]
  (let [down (z/down zloc)]
    (loop [loc down]
      (cond
        (nil? loc) nil
        (= (pz/node-id loc) id) loc
        :else (recur (z/right loc))))))

(defn print-diff-patch
  "Reads two tube network trees and prints transformation patch code."
  [old-tree new-tree]
  (let [diffs (tree-diff old-tree new-tree)
        form (diff->clj-transform diffs)]
    (if (empty? diffs)
      (println "No structural changes detected.")
      (do
        (println ";; PneumoZip structural transformation patch:")
        (clojure.pprint/pprint
         `(do
            (def ^:dynamic *network-root* ...)
            ~@form
            ;; Apply these to your network. Replace ... above with your root data.
            )))
      (println "(end patch)"))))
