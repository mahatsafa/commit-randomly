(ns pneumo.zipper-test
  (:require [clojure.test :refer [deftest is testing]]
            [clojure.zip :as z]
            [pneumo.zipper :as pz]))

(def sample-network
  [{:id "depot-main", :type :depot, :pressure 100.0}
   [{:id "junction-alpha", :type :junction, :pressure 95.0}
    [{:id "station-101", :type :station, :pressure 90.0}]]
   [{:id "station-102", :type :station, :pressure 92.0}]])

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
      (is (= "depot-main" (:id (pz/node-meta (z/up (z/up grandchild)))))))))
