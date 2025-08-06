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
!(add-atom &kb (: FACT9 (Observation disease_outbreak Mekelle)))
!(add-atom &kb (: FACT10 (Observation contaminated_water Mekelle)))
!(add-atom &kb (: FACT11 (Observation high_population_density AddisAbaba)))
!(add-atom &kb (: FACT12 (Observation lack_of_transport Gambella)))
!(add-atom &kb (: FACT13 (Observation conflict_zone Gondar)))
!(add-atom &kb (: FACT14 (Observation limited_food_supply Gambella)))
!(add-atom &kb (: FACT15 (Observation earthquake_zone DebreBirhan)))
!(add-atom &kb (: FACT16 (Observation infrastructure_damage DebreBirhan)))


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
;; Rule 8: Disease outbreak + contaminated water → health crisis
!(add-atom &kb (: health-crisis-rule
  (-> (Observation disease_outbreak $x)
      (-> (Observation contaminated_water $x)
          (Inference $x health_crisis)))))

;; Rule 9: Conflict + no medical facility → emergency zone
!(add-atom &kb (: emergency-zone-rule
  (-> (Observation conflict_zone $x)
      (-> (Observation has_no_medical_facility $x)
          (Inference $x emergency_zone)))))

;; Rule 10: Earthquake + infrastructure damage → unsafe zone
!(add-atom &kb (: unsafe-zone-rule
  (-> (Observation earthquake_zone $x)
      (-> (Observation infrastructure_damage $x)
          (Inference $x unsafe_zone)))))

;; Rule 11: High population + disease → outbreak risk
!(add-atom &kb (: outbreak-risk-rule
  (-> (Observation high_population_density $x)
      (-> (Observation disease_outbreak $x)
          (Inference $x outbreak_risk)))))

;; Rule 12: Food + transport issues → logistic crisis
!(add-atom &kb (: logistic-crisis-rule
  (-> (Observation limited_food_supply $x)
      (-> (Observation lack_of_transport $x)
          (Inference $x logistic_crisis)))))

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
!(syn &kb (fromNumber 4) (: $prf (Observation needs_food $x)))
;; What is the status of Mekelle?
!(syn &kb (fromNumber 4) (: $prf (Inference Mekelle health_crisis)))

;; Is Gondar an emergency zone?
!(syn &kb (fromNumber 4) (: $prf (Inference Gondar emergency_zone)))

;; Is DebreBirhan unsafe?
!(syn &kb (fromNumber 4) (: $prf (Inference DebreBirhan unsafe_zone)))

;; Is Addis Ababa at outbreak risk?
!(syn &kb (fromNumber 4) (: $prf (Inference AddisAbaba outbreak_risk)))

;; Is Gambella facing a logistics crisis?
!(syn &kb (fromNumber 4) (: $prf (Inference Gambella logistic_crisis)))



; The agent is built in line with Hyperon's architecture, which:

; Uses symbolic logic and inference (like match, syn, and bc_bem)

; Stores knowledge and rules in a declarative form

; Uses backward chaining to find proofs (depth-limited)