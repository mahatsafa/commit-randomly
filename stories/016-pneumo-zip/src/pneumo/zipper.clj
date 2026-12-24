(ns pneumo.zipper
  (:require [clojure.zip :as z]))

(defn network-branch?
  "Determines if a tube network node can have child branches.
   Expects nodes represented as vectors with a metadata map header."
  [node]
  (and (vector? node)
       (map? (first node))))

(defn network-children
  "Extracts child branches from a tube network node vector."
  [node]
  (rest node))

(defn make-network-node
  "Constructs a new tube network node vector with updated children."
  [node children]
  (into [(first node)] children))

(defn network-zip
  "Creates a Clojure zipper for traversing nested pneumatic tube network vectors."
  [root]
  (z/zipper network-branch? network-children make-network-node root))

(defn node-meta
  "Extracts the metadata map of the current zipper node."
  [loc]
  (when loc
    (let [node (z/node loc)]
      (if (vector? node)
        (first node)
        node))))

(defn station?
  "Returns true if zipper location is at a station node."
  [loc]
  (let [m (node-meta loc)]
    (= (:type m) :station)))

(defn junction?
  "Returns true if zipper location is at a junction node."
  [loc]
  (let [m (node-meta loc)]
    (= (:type m) :junction)))

(defn node-id
  "Gets the :id of the current node."
  [loc]
  (some-> (node-meta loc) :id))

(defn isolated-junction?
  "Returns true if this junction node has no child nodes that are also junctions."
  [loc]
  (and (junction? loc)
       (let [children (z/children loc)]
         (not-any? #(= (:type (first %)) :junction) children))))

(defn find-junctions-by-station-name
  "Returns a sequence of zipper locations at isolated junctions underneath a station
   with the given ID, using depth-first traversal."
  [zloc station-id]
  (letfn [(dfs [loc acc]
            (if (z/end? loc)
              acc
              (let [acc' (if (and (isolated-junction? loc)
                                  (some #(= station-id (:id (first %))) (z/children (z/up loc))))
                           (conj acc loc)
                           acc)]
                (recur (z/next loc) acc'))))]
    (when zloc
      (dfs zloc []))))

(defn find-station
  "Returns the zipper location of the first station node matching the given ID."
  [zloc station-id]
  (letfn [(advance [loc]
            (cond
              (z/end? loc) nil
              (and (station? loc) (= (node-id loc) station-id)) loc
              :else (recur (z/next loc))))]
    (advance zloc)))
