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
