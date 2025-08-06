;; Utility: Convert Number to Nat
(: fromNumber (-> Number Atom))
(= (fromNumber $n) (if (<= $n 0) Z (S (fromNumber (- $n 1)))))

;; Knowledge base space
!(bind! &kb (new-space))

;; Facts
!(add-atom &kb (: FACT1 (Observation needs_water Adama)))
!(add-atom &kb (: FACT2 (Observation has_no_electricity Adama)))
!(add-atom &kb (: FACT3 (Observation conflict_zone Adama)))
!(add-atom &kb (: FACT4 (Observation needs_food BahirDar)))
!(add-atom &kb (: FACT5 (Observation has_no_medical_facility Gondar)))
!(add-atom &kb (: FACT6 (Observation flood_risk DireDawa)))
!(add-atom &kb (: FACT7 (Observation needs_shelter Hawassa)))
!(add-atom &kb (: FACT8 (Observation earthquake_zone Hawassa)))

;; Rules
!(add-atom &kb (: urgent-need-rule
  (-> (Observation needs_water $x)
      (-> (Observation has_no_electricity $x)
          (Inference $x urgent_need)))))

!(add-atom &kb (: evacuation-rule
  (-> (Observation conflict_zone $x)
      (-> (Observation needs_water $x)
          (Inference $x must_evacuate)))))

!(add-atom &kb (: medical-crisis-rule
  (-> (Observation has_no_medical_facility $x)
      (Inference $x medical_crisis))))

!(add-atom &kb (: flood-danger-rule
  (-> (Observation flood_risk $x)
      (Inference $x must_evacuate))))

!(add-atom &kb (: quake-shelter-rule
  (-> (Observation earthquake_zone $x)
      (-> (Observation needs_shelter $x)
          (Inference $x must_evacuate)))))

!(add-atom &kb (: food-aid-rule
  (-> (Observation needs_food $x)
      (Inference $x needs_aid))))

!(add-atom &kb (: critical-zone-rule
  (-> (Inference $x urgent_need)
      (-> (Inference $x medical_crisis)
          (Inference $x critical_zone)))))


(: bc (-> $a                           ; Knowledge base space
          Nat                          ; Maximum depth
          $b                           ; Query
          $b))                         ; Result

;; Base case
(= (bc $kb $_ (: $prf $ccln)) (match $kb (: $prf $ccln) (: $prf $ccln)))

;; Recursive step
(= (bc $kb (S $k) (: ($prfabs $prfarg) $ccln))
   (let* (((: $prfabs (-> $prms $ccln)) (bc $kb $k (: $prfabs (-> $prms $ccln))))
          ((: $prfarg $prms) (bc $kb $k (: $prfarg $prms))))
     (: ($prfabs $prfarg) $ccln)))

;; Forward DTL Curried
(: fcc (-> $a                            ; Knowledge base space
           Nat                           ; Maximum depth
           $b                            ; Source
           $b))                          ; Conclusion

;; Base case
(= (fcc $kb $_ (: $prf $prms)) (: $prf $prms))

;; Recursive step
(= (fcc $kb (S $k) (: $prfarg $prms))
   (let (: $prfabs (-> $prms $ccln)) (bc $kb $k (: $prfabs (-> $prms $ccln)))
     (fcc $kb $k (: ($prfabs $prfarg) $ccln))))
(= (fcc $kb (S $k) (: $prfabs (-> $prms $ccln)))
    (let (: $prfarg $prms) (bc $kb $k (: $prfarg $prms))
     (fcc $kb $k (: ($prfabs $prfarg) $ccln))))



(: ifcc (-> $a                            ; Knowledge base space 
            Nat                           ; Depth
            Nat                           ; Number of iterations
            $b                            ; Source
            $b))                          ; Conclusion

;; Base case.  For now it terminates at exactly iteration Z to avoid
;; collecting too many redundant results.
(= (ifcc $kb $depth Z $prms) $prms)

;; Iterative step
(= (ifcc $kb $depth (S $k) $prms)
   (let* (($res (fcc $kb $depth $prms))
          ($cres (collapse $res))
          ($dummy (add-atoms-nodup $kb $cres)))
     (ifcc $kb $depth $k (superpose $cres))))




!(ifcc &kb (fromNumber 4) (fromNumber 1)  (: $conclusion (Observation  conflict_zone $y)))
!(match &kb (: $_ (Inference $city must_evacuate)))
