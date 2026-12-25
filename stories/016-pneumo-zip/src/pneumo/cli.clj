(ns pneumo.cli
  (:require [clojure.tools.cli :refer [parse-opts]]
            [clojure.edn :as edn]
            [clojure.java.io :as io]
            [clojure.string :as str]
            [pneumo.zipper :as pz]
            [pneumo.sim :as psim]
            [pneumo.diff :as pdiff])
  (:gen-class))

(def cli-options
  [["-f" "--file FILE" "Tube network EDN file"
    :default nil
    :parse-fn str
    :validate [#(.exists (io/file %)) "File not found."]]
   ["-o" "--output FORMAT" "Output format (edn, table)"
    :default "table"
    :parse-fn #(keyword %)
    :validate [#{:edn :table} "Must be edn or table."]]
   ["-t" "--trace FROM,TO" "Trace canister delivery: station1,station2"
    :parse-fn #(str/split % #",")
    :validate [(fn [v] (and (vector? v) (= 2 (count v)))) "Specify two comma-separated station IDs."]]
   ["-a" "--animate" "Animate canister tracing (default: true)."]
   ["-d" "--diff BEFORE,AFTER" "Structural diff patch: two EDN files"
    :parse-fn #(str/split % #",")
    :validate [(fn [v] (and (vector? v) (= 2 (count v)))) "Specify two comma-separated EDN file paths."]]
   ["-h" "--help" "Print this help and exit."]])

(defn usage [options-summary]
  (str "PneumoZip CLI - pneumatic tube network inspector\n"
       "\nUsage: pneumo-zip [options]\n\n"
       options-summary
       "\n"
       "Examples:\n"
       "  pneumo-zip -f depot.edn -o edn\n"
       "  pneumo-zip --file depot.edn --output table\n"
       "  pneumo-zip -f depot.edn --trace station-101,station-202\n"
       "  pneumo-zip --diff old.edn,new.edn\n"))

(defn error-msg [errors]
  (str "Errors:\n" (clojure.string/join \newline errors) "\n"))

(defn exit [status msg]
  (binding [*out* (if (zero? status) *out* *err*)]
    (println msg))
  (System/exit status))

(defn read-network-edn [file]
  (with-open [r (io/reader file)]
    (edn/read (java.io.PushbackReader. r))))

(defn print-network-summary [network format]
  (let [zloc (pz/network-zip network)
        leaves (pz/scan-leaf-pressure-losses zloc)]
    (case format
      :edn (prn leaves)
      :table
      (do
        (println (format "%-16s %-10s %-8s %-8s %-32s"
                         "Station" "Type" "Pres" "Loss" "Path"))
        (doseq [{:keys [id type pressure loss path]} leaves]
          (println (format "%-16s %-10s %-8s %-8s %-32s"
                           id (name type)
                           (str (or pressure "-"))
                           (str loss)
                           (clojure.string/join "→" path)))))
      (prn leaves))))

(defn run-trace [network from-id to-id opts]
  (psim/trace-delivery! network from-id to-id opts))

(defn run-diff [before after]
  (let [tree1 (read-network-edn before)
        tree2 (read-network-edn after)]
    (pdiff/print-diff-patch tree1 tree2)))

(defn -main [& args]
  (let [{:keys [options arguments errors summary]} (parse-opts args cli-options)]
    (cond
      (:help options) (exit 0 (usage summary))
      errors (exit 1 (error-msg errors))
      (and (:diff options) (not= 2 (count (:diff options))))
      (exit 1 "Specify --diff as two comma-separated EDN files.")
      (and (:diff options) (= 2 (count (:diff options))))
      (let [[before after] (:diff options)]
        (run-diff before after))
      (nil? (:file options)) (exit 1 "Missing EDN file. Use -f or --file.")
      :else
      (try
        (let [network (read-network-edn (:file options))]
          (if-let [[from-id to-id] (:trace options)]
            (let [opts {:animate? (boolean (:animate options))}]
              (run-trace network from-id to-id opts))
            (print-network-summary network (:output options))))
        (catch Exception e
          (exit 1 (str "Failed to read or process '" (:file options) "':\n" (.getMessage e))))))))
