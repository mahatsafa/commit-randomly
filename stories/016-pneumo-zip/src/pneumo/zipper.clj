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

(defn node-header
  "Metadata map at the head of a network vector, or the node when it is already a map."
  [node]
  (cond
    (vector? node) (first node)
    (map? node) node
    :else nil))

(defn node-meta
  "Extracts the metadata map of the current zipper node."
  [loc]
  (when loc
    (node-header (z/node loc))))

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
  "Returns zipper locations of junction nodes that directly contain a child
   with the given station id, using depth-first traversal."
  [zloc station-id]
  (letfn [(dfs [loc acc]
            (if (z/end? loc)
              acc
              (let [acc' (if (and (junction? loc)
                                  (some #(= station-id (:id (first %)))
                                        (z/children loc)))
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

(defn node-pressure
  "Returns the :pressure number on the current zipper node, or nil."
  [loc]
  (when loc
    (:pressure (node-meta loc))))

(defn path-nodes
  "Nodes from the zipper root to loc, inclusive.
   Ancestors come from clojure.zip/path; the current node is appended."
  [loc]
  (when loc
    (conj (vec (z/path loc)) (z/node loc))))

(defn pressure-profile
  "Accumulator scan of pressure loss along the zipper path to loc.
   Each entry is {:id :pressure :loss}. :loss is the running sum of
   parent-minus-child drops from the root through that node.
   The root entry always has a loss of 0.0. When a node omits
   :pressure, the previous numeric reading is carried forward so a
   later hop still measures loss against the last known value."
  [loc]
  (when loc
    (loop [nodes (path-nodes loc)
           prev-p nil
           acc 0.0
           out []]
      (if (seq nodes)
        (let [header (node-header (first nodes))
              p (:pressure header)
              step (if (and (number? prev-p) (number? p))
                     (- prev-p p)
                     0.0)
              acc' (+ acc step)]
          (recur (rest nodes)
                 (if (number? p) p prev-p)
                 acc'
                 (conj out {:id (:id header)
                            :pressure p
                            :loss acc'})))
        out))))

(defn accumulated-pressure-loss
  "Total pressure loss from the tube root to this location."
  [loc]
  (or (some-> (pressure-profile loc) peek :loss) 0.0))

(defn leaf-node?
  "True when loc is a terminal tube node (no child branches)."
  [loc]
  (and loc
       (not (z/end? loc))
       (or (not (z/branch? loc))
           (empty? (z/children loc)))))

(defn scan-leaf-pressure-losses
  "Depth-first walk from zloc. For every leaf, records the zipper
   path and the accumulated pressure loss from the root.
   Returns a vector of {:id :type :pressure :loss :path}."
  [zloc]
  (loop [loc zloc
         acc []]
    (cond
      (nil? loc) acc
      (z/end? loc) acc
      :else
      (recur (z/next loc)
             (if (leaf-node? loc)
               (conj acc {:id (node-id loc)
                          :type (:type (node-meta loc))
                          :pressure (node-pressure loc)
                          :loss (accumulated-pressure-loss loc)
                          :path (mapv #(:id (node-header %))
                                      (path-nodes loc))})
               acc)))))

(defn update-node-meta
  "Updates the metadata map header of the current zipper node using f and args."
  [loc f & args]
  (when loc
    (z/edit loc (fn [node]
                  (if (vector? node)
                    (into [(apply f (first node) args)] (rest node))
                    (apply f node args))))))

(defn replace-node
  "Replaces the entire node at the current zipper location with new-node."
  [loc new-node]
  (when loc
    (z/replace loc new-node)))

(defn append-child-node
  "Appends a new child node to the end of the current branch node's children."
  [loc new-child]
  (when (and loc (z/branch? loc))
    (z/append-child loc new-child)))

(defn splice-subtree
  "Splices a new subtree or node into the current zipper location, replacing
   the existing subtree at loc."
  [loc new-subtree]
  (replace-node loc new-subtree))

(defn remove-node
  "Removes the node at the current location and returns the zipper location of
   the node that would be visited next."
  [loc]
  (when loc
    (z/remove loc)))
