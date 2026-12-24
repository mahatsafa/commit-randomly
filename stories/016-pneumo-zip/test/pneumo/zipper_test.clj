(ns pneumo.zipper-test
  (:require [clojure.test :refer [deftest is testing]]
            [clojure.zip :as z]
            [pneumo.zipper :as pz]))

(def sample-network
  [{:id "depot-main", :type :depot, :pressure 100.0}
   [{:id "junction-alpha", :type :junction, :pressure 95.0}
    [{:id "station-101", :type :station, :pressure 90.0}]]
   [{:id "station-102", :type :station, :pressure 92.0}]
   [{:id "junction-beta", :type :junction, :pressure 93.0}
    [{:id "junction-gamma", :type :junction, :pressure 92.0}
     [{:id "station-201", :type :station, :pressure 87.0}]]
    [{:id "station-202", :type :station, :pressure 86.0}]]])

(deftest test-zipper-navigation
  (testing "zipper creation and root inspection"
    (let [zloc (pz/network-zip sample-network)]
      (is (= "depot-main" (:id (pz/node-meta zloc))))
      (is (z/branch? zloc))))

  (testing "downward and rightward navigation"
    (let [zloc (pz/network-zip sample-network)
          child-1 (z/down zloc)
          child-2 (z/right child-1)
          grandchild (z/down child-1)]
      (is (= "junction-alpha" (:id (pz/node-meta child-1))))
      (is (= "station-102" (:id (pz/node-meta child-2))))
      (is (= "station-101" (:id (pz/node-meta grandchild))))))

  (testing "upward navigation back to root"
    (let [zloc (pz/network-zip sample-network)
          grandchild (-> zloc z/down z/down)]
      (is (= "station-101" (:id (pz/node-meta grandchild))))
      (is (= "depot-main" (:id (pz/node-meta (z/up (z/up grandchild))))))))

  (testing "station? and junction? predicates"
    (let [zloc (pz/network-zip sample-network)
          jalpha (z/down zloc)
          s101 (z/down jalpha)
          jbeta (-> zloc z/down z/right z/right)
          sgamma (z/down jbeta)
          s201 (z/down sgamma)]
      (is (pz/junction? jalpha))
      (is (not (pz/junction? s101)))
      (is (pz/station? s101))
      (is (not (pz/station? jalpha)))
      (is (pz/junction? jbeta))
      (is (pz/junction? sgamma))
      (is (pz/station? s201))))

  (testing "find-station finds by id"
    (let [zloc (pz/network-zip sample-network)
          found (pz/find-station zloc "station-202")]
      (is found)
      (is (= "station-202" (pz/node-id found)))))

  (testing "isolated-junction? true only for junctions without child junctions"
    (let [zloc (pz/network-zip sample-network)
          jalpha (z/down zloc)
          jbeta (-> zloc z/down z/right z/right)
          sgamma (z/down jbeta)]
      (is (pz/isolated-junction? jalpha))
      (is (not (pz/isolated-junction? jbeta)))
      (is (pz/isolated-junction? sgamma))))

  (testing "find-junctions-by-station-name returns empty if not found"
    (let [zloc (pz/network-zip sample-network)]
      (is (empty? (pz/find-junctions-by-station-name zloc "no-such-station")))))

  (testing "find-junctions-by-station-name returns correct junctions under station"
    (let [zloc (pz/network-zip sample-network)
          found (pz/find-junctions-by-station-name zloc "station-202")]
      ;; Should find only :junction-beta, as :junction-gamma is not parent of station-202
      (is (= 1 (count found)))
      (is (= "junction-beta" (pz/node-id (first found)))))))
