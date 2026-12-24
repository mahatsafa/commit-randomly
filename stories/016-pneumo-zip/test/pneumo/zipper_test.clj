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
      (is (= 1 (count found)))
      (is (= "junction-beta" (pz/node-id (first found)))))))

(deftest test-pressure-loss-scan
  (testing "root profile has zero loss and the node pressure"
    (let [zloc (pz/network-zip sample-network)]
      (is (= 100.0 (pz/node-pressure zloc)))
      (is (= [{:id "depot-main" :pressure 100.0 :loss 0.0}]
             (pz/pressure-profile zloc)))
      (is (= 0.0 (pz/accumulated-pressure-loss zloc)))
      (is (not (pz/leaf-node? zloc)))))

  (testing "path profile accumulates hop drops to a deep station"
    (let [zloc (pz/network-zip sample-network)
          s201 (-> zloc z/down z/right z/right z/down z/down)]
      (is (pz/leaf-node? s201))
      (is (= [{:id "depot-main" :pressure 100.0 :loss 0.0}
              {:id "junction-beta" :pressure 93.0 :loss 7.0}
              {:id "junction-gamma" :pressure 92.0 :loss 8.0}
              {:id "station-201" :pressure 87.0 :loss 13.0}]
             (pz/pressure-profile s201)))
      (is (= 13.0 (pz/accumulated-pressure-loss s201)))
      (is (= ["depot-main" "junction-beta" "junction-gamma" "station-201"]
             (mapv #(:id (pz/node-header %)) (pz/path-nodes s201))))))

  (testing "leaf scan reports every terminal in depth-first order"
    (let [zloc (pz/network-zip sample-network)]
      (is (= [{:id "station-101"
               :type :station
               :pressure 90.0
               :loss 10.0
               :path ["depot-main" "junction-alpha" "station-101"]}
              {:id "station-102"
               :type :station
               :pressure 92.0
               :loss 8.0
               :path ["depot-main" "station-102"]}
              {:id "station-201"
               :type :station
               :pressure 87.0
               :loss 13.0
               :path ["depot-main" "junction-beta" "junction-gamma" "station-201"]}
              {:id "station-202"
               :type :station
               :pressure 86.0
               :loss 14.0
               :path ["depot-main" "junction-beta" "station-202"]}]
             (pz/scan-leaf-pressure-losses zloc)))))

  (testing "a pressure rise is a negative loss"
    (let [rise [{:id "root" :type :depot :pressure 10.0}
                [{:id "boosted" :type :station :pressure 12.0}]]
          zloc (pz/network-zip rise)
          leaf (z/down zloc)]
      (is (= -2.0 (pz/accumulated-pressure-loss leaf)))
      (is (= [{:id "boosted"
               :type :station
               :pressure 12.0
               :loss -2.0
               :path ["root" "boosted"]}]
             (pz/scan-leaf-pressure-losses zloc)))))

  (testing "missing pressure keeps the last known reading"
    (let [gapped [{:id "root" :type :depot :pressure 10.0}
                  [{:id "mid" :type :junction}
                   [{:id "end" :type :station :pressure 7.0}]]]
          zloc (pz/network-zip gapped)
          end (-> zloc z/down z/down)]
      (is (= [{:id "root" :pressure 10.0 :loss 0.0}
              {:id "mid" :pressure nil :loss 0.0}
              {:id "end" :pressure 7.0 :loss 3.0}]
             (pz/pressure-profile end)))))

  (testing "nil location and a lone leaf"
    (is (nil? (pz/pressure-profile nil)))
    (is (= 0.0 (pz/accumulated-pressure-loss nil)))
    (is (= [] (pz/scan-leaf-pressure-losses nil)))
    (let [lone [{:id "only" :type :station :pressure 50.0}]
          zloc (pz/network-zip lone)]
      (is (pz/leaf-node? zloc))
      (is (= [{:id "only"
               :type :station
               :pressure 50.0
               :loss 0.0
               :path ["only"]}]
             (pz/scan-leaf-pressure-losses zloc))))))
