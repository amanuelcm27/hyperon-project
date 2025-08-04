;; Define cast functions between Nat and Number
(: fromNumber (-> Number Atom))
(= (fromNumber $n) (if (<= $n 0) Z (S (fromNumber (- $n 1)))))

;; Knowledge base
!(bind! &kb (new-space))
!(add-atom &kb (: FACT1 (Evaluation croaks Fritz)))
!(add-atom &kb (: FACT2 (Evaluation chirps Tweety)))
!(add-atom &kb (: FACT4 (Inheritance Tweety yellow)))
!(add-atom &kb (: FACT5 (Evaluation eats_flies Tweety)))
!(add-atom &kb (: FACT5 (Evaluation eats_flies Fritz)))
!(add-atom &kb (: FACT5 (Evaluation sings Tweety)))

;; Rule base
!(bind! &rb (new-space))

; !(add-atom &kb (: canary-yellow-rule
;       (->
;             (Inheritance $x canary) ;; if something is a canary
;                (Inheritance $x yellow)) ;; then it's yellow
;    ))
; !(add-atom &kb (: frog-green-rule
;          (->  ;; 
;           (Inheritance $x frog) ;; if something is a frog
;              (Inheritance $x green)))) ;; then it's green

!(add-atom &kb (: chirps-sings-canary-rule 
    (-> (Evaluation chirps $x)  ;; if something chirps
            (-> (Evaluation sings $x) ;; and sings
                   (Inheritance $x canary))))) ;; then it's a canary

!(add-atom &kb ( : croaks-eats_flies-frog-rule 
    (-> (Evaluation croaks $x) ;; if something croaks
          (-> (Evaluation eats_flies $x) ;; and eats flies
                  (Inheritance $x frog))))) ;; then it's a frog




; ;; Backward chainer
(: bc_bem (-> Atom Nat Atom))
;; Base case
(= (bc_bem $conclusion $depth)
   (match &kb $conclusion $conclusion))

; ;; Recursive step
(= (bc_bem $conclusion (S $k))
   (match &rb (-> $premise1 $premise2 $conclusion)        
          (let* (($premise1 (bc_bem $premise1 $k))     
                 ($premise2 (bc_bem $premise2 $k)))    
            $conclusion)))                                     


;; Backward chainer/synthesizer
                      ; Result

;; Base case
(= (syn $kb $_ (: $prf $ccln)) (match $kb (: $prf $ccln) (: $prf $ccln)))

;; Recursive step
(= (syn $kb (S $k) (: ($prfabs $prfarg) $ccln))
   (let* (
      ((: $prfabs (-> $prms $ccln)) (syn $kb $k (: $prfabs (-> $prms $ccln))))
      ((: $prfarg $prms) (syn $kb $k (: $prfarg $prms))))
      (: ($prfabs $prfarg) $ccln)))


;; run the backward chainer to find out "What is green?" by defining a target

!(syn &kb (fromNumber 4) (: $prf (Inheritance  $x canary)) )

; [(: (frog-green-rule ((croaks-eaats_flies-frog-rule FACT1) FACT5)) 
;     (Inheritance Fritz green))]
