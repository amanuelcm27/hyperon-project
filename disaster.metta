;; -------- Utility: Convert Number to Nat --------
(: fromNumber (-> Number Atom))
(= (fromNumber $n) (if (<= $n 0) Z (S (fromNumber (- $n 1)))))

;; -------- Knowledge Base --------
!(bind! &kb (new-space))
;; Observations about cities
!(add-atom &kb (: FACT1 (Observation needs_water Adama)))
!(add-atom &kb (: FACT2 (Observation has_no_electricity Adama)))
!(add-atom &kb (: FACT3 (Observation conflict_zone Adama)))
!(add-atom &kb (: FACT4 (Observation needs_food BahirDar)))
!(add-atom &kb (: FACT5 (Observation has_no_medical_facility Gondar)))
!(add-atom &kb (: FACT6 (Observation flood_risk DireDawa)))
!(add-atom &kb (: FACT7 (Observation needs_shelter Hawassa)))
!(add-atom &kb (: FACT8 (Observation earthquake_zone Hawassa)))


;; -------- Rules Base --------
!(bind! &rb (new-space))

;; Rule 1: Urgent need
!(add-atom &kb (: urgent-need-rule
   (-> (Observation needs_water $x)
       (-> (Observation has_no_electricity $x)
           (Inference $x urgent_need)))))

;; Rule 2: Evacuation due to conflict
!(add-atom &kb (: evacuation-rule
  (-> (Observation conflict_zone $x)
      (-> (Observation needs_water $x)
          (Inference $x must_evacuate)))))

;; Rule 3: Medical crisis
!(add-atom &kb (: medical-crisis-rule
  (-> (Observation has_no_medical_facility $x)
      (Inference $x medical_crisis))))

;; Rule 4: Flood danger
!(add-atom &kb (: flood-danger-rule
  (-> (Observation flood_risk $x)
      (Inference $x must_evacuate))))

;; Rule 5: Earthquake vulnerability + shelter need
!(add-atom &kb (: quake-shelter-rule
  (-> (Observation earthquake_zone $x)
      (-> (Observation needs_shelter $x)
          (Inference $x must_evacuate)))))

;; Rule 6: Food shortage implies aid requirement
!(add-atom &kb (: food-aid-rule
  (-> (Observation needs_food $x)
      (Inference $x needs_aid))))

;; Rule 7: If urgent need and medical crisis, declare as critical zone
!(add-atom &kb (: critical-zone-rule
  (-> (Inference $x urgent_need)
      (-> (Inference $x medical_crisis)
          (Inference $x critical_zone)))))

;; -------- Backward Chainer --------
(: bc_bem (-> Atom Nat Atom))

;; Base case: if goal is in KB
(= (bc_bem $goal $depth)
   (match &kb $goal $goal))

;; Recursive: match rule and prove premises
(= (bc_bem $goal (S $k))
   (match &rb (-> $p1 $p2 $goal)
          (let* (($p1 (bc_bem $p1 $k))
                 ($p2 (bc_bem $p2 $k)))
          $goal)))

;; -------- Synthesizer --------

(= (syn $kb $_ (: $prf $ccln))
   (match $kb (: $prf $ccln) (: $prf $ccln)))

(= (syn $kb (S $k) (: ($prfabs $prfarg) $ccln))
   (let* (
     ((: $prfabs (-> $prms $ccln)) (syn $kb $k (: $prfabs (-> $prms $ccln))))
     ((: $prfarg $prms) (syn $kb $k (: $prfarg $prms))))
     (: ($prfabs $prfarg) $ccln)))

;; -------- Run Inference Tests --------

;; Test: What does Adama need?
!(syn &kb (fromNumber 4) (: $prf (Inference Adama $x)))

;; Test: Is BahirDar in need of aid?
!(syn &kb (fromNumber 4) (: $prf (Inference BahirDar needs_aid)))

;; Test: Is DireDawa needing evacuation?
!(syn &kb (fromNumber 4) (: $prf (Inference DireDawa must_evacuate)))

;; Test: Is Hawassa in danger?
!(syn &kb (fromNumber 4) (: $prf (Inference Hawassa must_evacuate)))

;; Test: Is Gondar in critical condition?
!(syn &kb (fromNumber 4) (: $prf (Inference Gondar critical_zone)))



; The agent is built in line with Hyperon's architecture, which:

; Uses symbolic logic and inference (like match, syn, and bc_bem)

; Stores knowledge and rules in a declarative form

; Uses backward chaining to find proofs (depth-limited)