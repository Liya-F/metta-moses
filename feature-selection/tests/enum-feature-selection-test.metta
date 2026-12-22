!(import! &self ../../utilities/general-helpers)
!(import! &self ../../parameters/registry)
!(import! &self ../../parameters/defaults)
!(import! &self ../../parameters/cli)
!(import! &self ../../utilities/list-methods)
!(import! &self ../../utilities/pair)
!(import! &self ../../utilities/map)
!(import! &self ../../utilities/ordered-multimap)
!(import! &self ../../utilities/ordered-set)
!(import! &self ../../utilities/ordered-multiset)
!(import! &self ../../utilities/nodeId)
!(import! &self ../../utilities/lazy-random-selector)
!(import! &self ../../utilities/lru-cache)

!(import! &self ../../reduct/boolean-reduct/rte-helpers)
!(import! &self ../../reduct/boolean-reduct/cut-unnecessary-or)
!(import! &self ../../reduct/boolean-reduct/cut-unnecessary-and)
!(import! &self ../../reduct/boolean-reduct/n-ary-propagate-not)
!(import! &self ../../reduct/boolean-reduct/n-ary-gather-junctors)
!(import! &self ../../reduct/boolean-reduct/delete-inconsistent-handle)
!(import! &self ../../reduct/boolean-reduct/zero-constraint-subsumption)
!(import! &self ../../reduct/boolean-reduct/one-constraint-subsumption)
!(import! &self ../../reduct/boolean-reduct/promote-common-constraints)
!(import! &self ../../reduct/boolean-reduct/reduce-to-elegance)

!(import! &self ../../utilities/tree)
!(import! &self ../../reduct/enum-reduct/enum-helpers)
!(import! &self ../../reduct/enum-reduct/reduce-cond-const)
!(import! &self ../../reduct/enum-reduct/reduce-cond-else)
!(import! &self ../../reduct/enum-reduct/reduce-cond-adjacent)
!(import! &self ../../reduct/enum-reduct/reduce-cond-arg)
!(import! &self ../../reduct/enum-reduct/enum-reduction)

!(import! &self ../../scoring/cacheSpace)
!(import! &self ../../scoring/fitness)
!(import! &self ../../scoring/enum-ops)
!(import! &self ../../scoring/boolean-ops)
!(import! &self ../../scoring/bscore)
!(import! &self ../../scoring/cscore)
!(import! &self ../../scoring/precision-bscore)

!(import! &self ../../feature-selection/feature-selection-helpers)
!(import! &self ../../feature-selection/similarity-scorers)
!(import! &self ../../feature-selection/select-top-features)
!(import! &self ../../feature-selection/simple)
!(import! &self ../../feature-selection/incremental-feature-selection)
!(import! &self ../../feature-selection/stochasitc-maximum-dependency)
!(import! &self ../../feature-selection/random-feature-selection)

!(import! &self ../../representation/knob-representation)
!(import! &self ../../representation/lsk)
!(import! &self ../../representation/disc-probe)
!(import! &self ../../representation/logical-probe)
!(import! &self ../../representation/sample-logical-perms)
!(import! &self ../../representation/logical-canonize)
!(import! &self ../../representation/add-logical-knobs)
!(import! &self ../../representation/build-logical)
!(import! &self ../../representation/build-action)
!(import! &self ../../representation/build-knobs)
!(import! &self ../../representation/candidate)
!(import! &self ../../representation/representation)

!(import! &self ../../moses/neighborhood-sampling)
!(import! &self ../../optimization/hillclimbing/crossover-helpers)
!(import! &self ../../optimization/hillclimbing/crossover)
!(import! &self ../../optimization/hillclimbing/hill-climbing-helpers)
!(import! &self ../../feature-selection/hc)
!(import! &self ../../feature-selection/feature-selection-main)
!(import! &self ../../representation/instance)
!(import! &self ../../deme/deme-id-creation)
!(import! &self ../../deme/create-deme)
!(import! &self ../../deme/score-deme)
!(import! &self ../../deme/merge-demes)
!(import! &self ../../deme/expand-deme)

!(py-call (random.seed 42))

!(bind! &enumFsDeme4 (new-space))
!(add-atom &enumFsDeme4 (mkRep () ()))
!(add-atom &enumFsDeme4 (mkSInstSet ()))
!(add-atom &enumFsDeme4 (mkDemeId ()))

!(bind! &enumFsDeme3 (new-space))
!(add-atom &enumFsDeme3 (mkRep () ()))
!(add-atom &enumFsDeme3 (mkSInstSet ()))
!(add-atom &enumFsDeme3 (mkDemeId ()))

;; ============================================================================
;; 1. Hand-computable Mutual Information checks on Enum columns
;; ============================================================================

;; Uniform 2-class enum target determined 1-to-1 by F0: H(Y) = 1.0, MI(F0; Y) = 1.0.
!(assertEqual
  (mutualInformation
    (cons (mkEnum "a") (cons (mkEnum "a") (cons (mkEnum "b") (cons (mkEnum "b") ()))))
    (cons (mkEnum "yes") (cons (mkEnum "yes") (cons (mkEnum "no") (cons (mkEnum "no") ())))))
  1.0)

;; Uniform 3-class enum target determined 1-to-1 by F0:
;; mutualInformation calls (roundN ... 3), so log2(3) = 1.58496... rounds to 1.585.
!(assertEqual
  (mutualInformation
    (cons (mkEnum "x") (cons (mkEnum "y") (cons (mkEnum "z") ())))
    (cons (mkEnum "c1") (cons (mkEnum "c2") (cons (mkEnum "c3") ()))))
  1.585)

;; ============================================================================
;; 2. Mixed Bool + Enum inputs with 3-class Enum target: top-1 & rd
;; ============================================================================
(= (mixedEnumTable)
   (mkITable
     (cons (cons True (cons False (cons True (cons False (cons True (cons False ()))))))
     (cons (cons (mkEnum "x") (cons (mkEnum "x") (cons (mkEnum "y") (cons (mkEnum "y") (cons (mkEnum "z") (cons (mkEnum "z") ()))))))
     (cons (cons (mkEnum "p") (cons (mkEnum "q") (cons (mkEnum "p") (cons (mkEnum "q") (cons (mkEnum "p") (cons (mkEnum "q") ()))))))
     (cons (cons True (cons True (cons True (cons True (cons True (cons True ()))))))
     (cons (cons (mkEnum "c1") (cons (mkEnum "c1") (cons (mkEnum "c2") (cons (mkEnum "c2") (cons (mkEnum "c3") (cons (mkEnum "c3") ())))))) ())))))
     (cons F0 (cons F1 (cons F2 (cons F3 (cons Out ())))))))

(= (emptyEnumXmplr)
   (buildTree (quote (cond (mkEnum "c1")))))

;; sim, smd, inc all select F1 (index 1) as the exact top-1 feature.
!(assertEqual
  (featureSelector sim (mixedEnumTable) 0.0 (emptyEnumXmplr) 2 1 False () False 0 False ja 1 mi &enumFsDeme4)
  ((1)))

!(assertEqual
  (featureSelector smd (mixedEnumTable) 0.0 (emptyEnumXmplr) 2 1 False () False 0 False ja 1 mi &enumFsDeme4)
  ((1)))

!(assertEqual
  (featureSelector inc (mixedEnumTable) 0.0 (emptyEnumXmplr) 2 1 False () False 0 False ja 1 mi &enumFsDeme4)
  ((1)))

;; rd samples without replacement (documented deviation from C++ in random-feature-selection.metta),
;; so targetSize=2 always returns 2 unique feature indices.
!(assertEqual
  (size-atom (car-atom (featureSelector rd (mixedEnumTable) 0.0 (emptyEnumXmplr) 2 2 False () False 0 False ja 1 mi &enumFsDeme4)))
  2)

;; applyMutualInformationBasedScore returns scored instances in reverse input order:
;; index 0 is (0 0 1 0) [F2] and index 1 is (0 1 0 0) [F1]. Verify F1 scores higher than F2.
!(assertEqual
  (let $scored (applyMutualInformationBasedScore
                 (cons (mkInst (0 1 0 0)) (cons (mkInst (0 0 1 0)) ()))
                 (mixedEnumTable) 50.0 ())
    (let* (((mkSInst (mkPair (mkInst (0 0 1 0)) $sF2)) (List.getByIdx $scored 0))
           ((mkSInst (mkPair (mkInst (0 1 0 0)) $sF1)) (List.getByIdx $scored 1)))
      (> $sF1 $sF2)))
  True)

;; ============================================================================
;; 3. Pure-Bool inputs with Enum target & automatic LRU reset across tables
;; ============================================================================
(= (boolInEnumOutTable)
   (mkITable
     (cons (cons True (cons True (cons False (cons False ()))))
     (cons (cons True (cons False (cons True (cons False ()))))
     (cons (cons False (cons False (cons False (cons False ()))))
     (cons (cons (mkEnum "pos") (cons (mkEnum "pos") (cons (mkEnum "neg") (cons (mkEnum "neg") ())))) ()))))
     (cons A (cons B (cons C (cons Out ()))))))

;; No manual clear-lru between mixedEnumTable (where index 0 had MI=0) and boolInEnumOutTable
;; (where index 0 has MI=1.0): smd and inc must both pick ((0)), not stale cached scores.
!(assertEqual
  (featureSelector sim (boolInEnumOutTable) 0.5 (emptyEnumXmplr) 2 1 False () False 0 False ja 1 mi &enumFsDeme3)
  ((0)))

!(assertEqual
  (featureSelector smd (boolInEnumOutTable) 0.0 (emptyEnumXmplr) 2 1 False () False 0 False ja 1 mi &enumFsDeme3)
  ((0)))

!(assertEqual
  (featureSelector inc (boolInEnumOutTable) 0.0 (emptyEnumXmplr) 2 1 False () False 0 False ja 1 mi &enumFsDeme3)
  ((0)))

;; ============================================================================
;; 4. Joint-interaction enum dataset (weak singletons, strong pair {0, 1})
;; ============================================================================
;; Out = XOR(A, B) mapped to (mkEnum "odd") / (mkEnum "even").
;; MI(A; Out) = 0, MI(B; Out) = 0, MI(C; Out) = 0, MI((A, B); Out) = 1.0.
(= (xorEnumTable)
   (mkITable
     (cons (cons True (cons True (cons False (cons False ()))))
     (cons (cons True (cons False (cons True (cons False ()))))
     (cons (cons True (cons True (cons True (cons True ()))))
     (cons (cons (mkEnum "even") (cons (mkEnum "odd") (cons (mkEnum "odd") (cons (mkEnum "even") ())))) ()))))
     (cons A (cons B (cons C (cons Out ()))))))

;; simple (single-feature MI with threshold 0.1) misses the pair.
!(assertEqual
  (simpleFeatureSelector 0.1 2 False (xorEnumTable) ())
  ((0 ())))

;; incremental with maxInteraction=2 finds {0, 1} (no manual clear-lru needed).
!(assertEqual
  (let* (($res (incremental-feature-selection (xorEnumTable) 0.5 0 -1 2 0.01))
         ($pair (List.head $res))
         ($fs (List.getByIdx $pair 1)))
    (isEqual $fs (0 1)))
  True)

;; smd with topSize=3 equals the feature count (3), so all tied singletons (MI=0) survive step 1
;; deterministically and combine into {0, 1} on step 2.
!(assertEqual
  (let* (($res (smd-feature-selection (xorEnumTable) 2 0.0 3 ()))
         (($score $fs) (car-atom $res)))
    (and (== (size-atom $fs) 2)
         (and (is-member 0 $fs) (is-member 1 $fs))))
  True)

;; ============================================================================
;; 5. Multi-deme diversity ranking (exact ordered picks)
;; ============================================================================
;; With pressure=2 and Jaccard, (1 2) has J((1), (1 2)) = 0.5 -> penalty 1.0,
;; dropping 0.5 - 1.0 = -0.5 below (0)'s 0.3, so second pick must be (0).
!(assertEqual
  (selectTopFts (mixedEnumTable) 2 -1 False ja ((1.585 (1)) (0.5 (1 2)) (0.3 (0))) 2)
  ((1) (0)))

;; With pressure=0, no penalty is applied so second pick is (1 2).
!(assertEqual
  (selectTopFts (mixedEnumTable) 0 -1 False ja ((1.585 (1)) (0.5 (1 2)) (0.3 (0))) 2)
  ((1) (1 2)))

;; With pressure=2 and MI similarity, nDeme=2 returns 2 feature sets.
!(assertEqual
  (size-atom (selectTopFts (mixedEnumTable) 2 -1 False mi ((1.585 (1)) (0.5 (1 2)) (0.3 (0))) 2))
  2)

;; ============================================================================
;; 6. Non-empty cond exemplar: restrictToIncorrect & initXmplrFts (increase_target_size)
;; ============================================================================
(= (condFixTable)
   (mkITable
     (cons (cons True  (cons True  (cons False (cons False ()))))
     (cons (cons True  (cons False (cons True  (cons False ()))))
     (cons (cons (mkEnum "pos") (cons (mkEnum "neg") (cons (mkEnum "pos") (cons (mkEnum "neg") ())))) ())))
     (cons A (cons B (cons Out ())))))

(= (condAxmplr)
   (buildTree (quote (cond A (mkEnum "pos") (mkEnum "neg")))))

;; Exemplar uses A (index 0) and is wrong on rows 1 and 2; restrictToIncorrect blanks A
;; so sim picks B (index 1).
!(assertEqual
  (featureSelector sim (restrictToIncorrect (condAxmplr) (condFixTable)) 0.0 (condAxmplr) 2 1 False () False 0 False ja 1 mi &enumFsDeme3)
  ((1)))

;; initXmplrFts=True increases targetSize (1 + 1 = 2) and seeds with exemplar feature A (0) -> {0, 1}.
!(assertEqual
  (isEqual (car-atom (featureSelector smd (condFixTable) 0.0 (condAxmplr) 2 1 True () False 0 False ja 1 mi &enumFsDeme3)) (0 1))
  True)

;; ============================================================================
;; 7. Negative tests with exact error messages (pre & continuous inputs)
;; ============================================================================
!(assertEqual
  (featureSetScorer (mixedEnumTable) pre 50.0 1.0 0.5 1.0 True ((mkInst (0 1 0 0))))
  (Error (mixedEnumTable) "featureSetScorer: pre (precision_bscore) only supports Boolean targets; use mi for enum targets"))

!(assertEqual
  (featureSelection hc (mixedEnumTable) 0.0 1 () pre &enumFsDeme4)
  (Error pre "featureSelection: pre (precision_bscore) only supports Boolean targets; use mi for enum targets"))

;; Mixed Bool + Continuous input + Enum target (Iris-style): whole-table check rejects fsAlgo != None.
(= (mixedBoolContinEnumTable)
   (mkITable
     ((True True False False)
      (1.4  1.4  4.7   4.5)
      ((mkEnum "setosa") (mkEnum "setosa") (mkEnum "versicolor") (mkEnum "versicolor")))
     (has_petal petal_length species)))

!(assertEqual
  (featureSelector sim (mixedBoolContinEnumTable) 0.0 (emptyEnumXmplr) 2 1 False () False 0 False ja 1 mi &enumFsDeme4)
  (Error sim "featureSelector: continuous inputs are not supported yet; use --fsAlgo=None"))
