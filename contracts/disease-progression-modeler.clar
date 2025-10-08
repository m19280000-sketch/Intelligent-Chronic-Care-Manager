;; title: disease-progression-modeler
;; version: 1.0.0
;; summary: Machine learning prediction of chronic disease trajectories with automated care plan adjustments
;; description: Advanced AI-driven contract for predicting disease progression and optimizing care plans for chronic conditions

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u400))
(define-constant ERR_PATIENT_NOT_FOUND (err u401))
(define-constant ERR_INVALID_DISEASE_TYPE (err u402))
(define-constant ERR_INVALID_SCORE (err u403))
(define-constant ERR_MODEL_NOT_FOUND (err u404))
(define-constant ERR_CARE_PLAN_NOT_FOUND (err u405))
(define-constant ERR_INVALID_BIOMARKER (err u406))
(define-constant ERR_INVALID_TIMEFRAME (err u407))

;; Disease types
(define-constant DIABETES "diabetes")
(define-constant HYPERTENSION "hypertension")
(define-constant CARDIOVASCULAR "cardiovascular")
(define-constant COPD "copd")
(define-constant KIDNEY_DISEASE "kidney-disease")
(define-constant ARTHRITIS "arthritis")
(define-constant MENTAL_HEALTH "mental-health")
(define-constant CANCER "cancer")

;; Risk levels
(define-constant RISK_LOW u1)
(define-constant RISK_MODERATE u2)
(define-constant RISK_HIGH u3)
(define-constant RISK_CRITICAL u4)

;; Progression stages
(define-constant STAGE_EARLY u1)
(define-constant STAGE_MODERATE u2)
(define-constant STAGE_ADVANCED u3)
(define-constant STAGE_SEVERE u4)
(define-constant STAGE_END_STAGE u5)

;; Model parameters
(define-constant MAX_PROGRESSION_SCORE u100)
(define-constant MIN_PROGRESSION_SCORE u0)
(define-constant PREDICTION_CONFIDENCE_THRESHOLD u75)
(define-constant CARE_PLAN_ADJUSTMENT_THRESHOLD u60)
(define-constant BIOMARKER_CHANGE_THRESHOLD u20)

;; data vars
(define-data-var next-patient-id uint u1)
(define-data-var next-prediction-id uint u1)
(define-data-var next-care-plan-id uint u1)
(define-data-var total-patients uint u0)
(define-data-var total-predictions uint u0)
(define-data-var model-accuracy-rate uint u0)
(define-data-var average-progression-score uint u0)

;; data maps
;; Patient chronic disease profiles
(define-map patient-disease-profiles
  { patient-id: (string-ascii 64) }
  {
    primary-disease: (string-ascii 32),
    secondary-diseases: (string-ascii 256),
    age: uint,
    gender: (string-ascii 10),
    diagnosis-date: uint,
    genetic-risk-factors: (string-ascii 256),
    lifestyle-factors: (string-ascii 256),
    family-history: (string-ascii 256),
    current-stage: uint,
    last-updated: uint,
    healthcare-provider: principal
  }
)

;; Disease progression predictions
(define-map progression-predictions
  { prediction-id: uint }
  {
    patient-id: (string-ascii 64),
    disease-type: (string-ascii 32),
    current-progression-score: uint,
    predicted-progression-score: uint,
    time-horizon: uint,
    risk-level: uint,
    confidence-score: uint,
    key-risk-factors: (string-ascii 512),
    predicted-complications: (string-ascii 256),
    intervention-recommendations: (string-ascii 512),
    prediction-date: uint,
    model-version: (string-ascii 16)
  }
)

;; Biomarker tracking and analysis
(define-map biomarker-data
  { patient-id: (string-ascii 64), biomarker-type: (string-ascii 32) }
  {
    current-value: uint,
    previous-value: uint,
    target-range-min: uint,
    target-range-max: uint,
    trend-direction: (string-ascii 16),
    change-percentage: uint,
    last-measured: uint,
    clinical-significance: (string-ascii 64),
    alert-triggered: bool
  }
)

;; Care plan management
(define-map care-plans
  { care-plan-id: uint }
  {
    patient-id: (string-ascii 64),
    disease-type: (string-ascii 32),
    plan-type: (string-ascii 32),
    medications: (string-ascii 512),
    dosage-adjustments: (string-ascii 256),
    lifestyle-interventions: (string-ascii 512),
    monitoring-frequency: uint,
    follow-up-schedule: (string-ascii 256),
    target-outcomes: (string-ascii 256),
    effectiveness-score: uint,
    created-date: uint,
    last-modified: uint,
    status: (string-ascii 16)
  }
)

;; ML model parameters and weights
(define-map prediction-models
  { disease-type: (string-ascii 32), model-version: (string-ascii 16) }
  {
    algorithm-type: (string-ascii 32),
    feature-weights: (string-ascii 512),
    accuracy-score: uint,
    training-data-size: uint,
    last-updated: uint,
    validation-score: uint,
    bias-correction: uint,
    is-active: bool
  }
)

;; Outcome tracking for model validation
(define-map actual-outcomes
  { prediction-id: uint }
  {
    actual-progression-score: uint,
    prediction-accuracy: uint,
    time-to-outcome: uint,
    complications-occurred: (string-ascii 256),
    intervention-effectiveness: uint,
    patient-adherence: uint,
    outcome-recorded-date: uint,
    notes: (string-ascii 256)
  }
)

;; Disease interaction patterns
(define-map disease-interactions
  { primary-disease: (string-ascii 32), secondary-disease: (string-ascii 32) }
  {
    interaction-type: (string-ascii 32),
    severity-multiplier: uint,
    progression-acceleration: uint,
    treatment-complications: (string-ascii 256),
    monitoring-requirements: (string-ascii 256),
    clinical-evidence: (string-ascii 128)
  }
)

;; Healthcare provider credentials
(define-map healthcare-providers
  { provider-principal: principal }
  {
    provider-name: (string-ascii 128),
    specialization: (string-ascii 64),
    license-number: (string-ascii 32),
    years-experience: uint,
    patient-count: uint,
    prediction-accuracy: uint,
    last-active: uint,
    certification-status: bool
  }
)

;; public functions

;; Register patient disease profile
(define-public (register-patient-profile
  (patient-id (string-ascii 64))
  (primary-disease (string-ascii 32))
  (secondary-diseases (string-ascii 256))
  (age uint)
  (gender (string-ascii 10))
  (diagnosis-date uint)
  (genetic-risk-factors (string-ascii 256))
  (lifestyle-factors (string-ascii 256))
  (family-history (string-ascii 256))
  (current-stage uint)
  )
  (begin
    ;; Validate input parameters
    (asserts! (and (>= age u18) (<= age u120)) (err u408))
    (asserts! (and (>= current-stage STAGE_EARLY) (<= current-stage STAGE_END_STAGE)) (err u409))
    (asserts! (is-valid-disease-type primary-disease) ERR_INVALID_DISEASE_TYPE)
    
    ;; Store patient profile
    (map-set patient-disease-profiles
      {patient-id: patient-id}
      {
        primary-disease: primary-disease,
        secondary-diseases: secondary-diseases,
        age: age,
        gender: gender,
        diagnosis-date: diagnosis-date,
        genetic-risk-factors: genetic-risk-factors,
        lifestyle-factors: lifestyle-factors,
        family-history: family-history,
        current-stage: current-stage,
        last-updated: stacks-block-height,
        healthcare-provider: tx-sender
      }
    )
    
    ;; Update statistics
    (var-set total-patients (+ (var-get total-patients) u1))
    (var-set next-patient-id (+ (var-get next-patient-id) u1))
    
    (ok true)
  )
)

;; Generate disease progression prediction
(define-public (generate-progression-prediction
  (patient-id (string-ascii 64))
  (disease-type (string-ascii 32))
  (time-horizon uint)
  )
  (let 
    (
      (prediction-id (var-get next-prediction-id))
      (patient-profile (unwrap! (map-get? patient-disease-profiles {patient-id: patient-id}) ERR_PATIENT_NOT_FOUND))
      (current-score (calculate-current-progression-score patient-profile))
      (predicted-score (calculate-predicted-progression-score patient-profile time-horizon))
      (risk-level (determine-risk-level predicted-score))
      (confidence (calculate-confidence-score patient-profile disease-type))
    )
    ;; Validate inputs
    (asserts! (and (>= time-horizon u1) (<= time-horizon u60)) ERR_INVALID_TIMEFRAME)
    (asserts! (is-valid-disease-type disease-type) ERR_INVALID_DISEASE_TYPE)
    (asserts! (>= confidence PREDICTION_CONFIDENCE_THRESHOLD) (err u410))
    
    ;; Store prediction
    (map-set progression-predictions
      {prediction-id: prediction-id}
      {
        patient-id: patient-id,
        disease-type: disease-type,
        current-progression-score: current-score,
        predicted-progression-score: predicted-score,
        time-horizon: time-horizon,
        risk-level: risk-level,
        confidence-score: confidence,
        key-risk-factors: (identify-key-risk-factors patient-profile),
        predicted-complications: (predict-complications patient-profile predicted-score),
        intervention-recommendations: (generate-intervention-recommendations risk-level disease-type),
        prediction-date: stacks-block-height,
        model-version: "v1.0"
      }
    )
    
    ;; Auto-generate care plan if high risk
    (if (>= risk-level RISK_HIGH)
      (begin
        (unwrap-panic (auto-generate-care-plan patient-id disease-type predicted-score))
        true
      )
      true
    )
    
    ;; Update statistics
    (var-set next-prediction-id (+ prediction-id u1))
    (var-set total-predictions (+ (var-get total-predictions) u1))
    (unwrap-panic (update-average-progression-score predicted-score))
    
    (ok prediction-id)
  )
)

;; Update biomarker data
(define-public (update-biomarker
  (patient-id (string-ascii 64))
  (biomarker-type (string-ascii 32))
  (new-value uint)
  (target-min uint)
  (target-max uint)
  )
  (let 
    (
      (existing-data (map-get? biomarker-data {patient-id: patient-id, biomarker-type: biomarker-type}))
    )
    (asserts! (and (>= new-value u0) (<= new-value u1000)) ERR_INVALID_BIOMARKER)
    (asserts! (< target-min target-max) ERR_INVALID_BIOMARKER)
    
    (match existing-data
      previous-data
      (let 
        (
          (change-pct (calculate-percentage-change (get current-value previous-data) new-value))
          (trend (determine-trend-direction (get current-value previous-data) new-value))
          (alert-needed (or (< new-value target-min) (> new-value target-max)))
        )
        (map-set biomarker-data
          {patient-id: patient-id, biomarker-type: biomarker-type}
          {
            current-value: new-value,
            previous-value: (get current-value previous-data),
            target-range-min: target-min,
            target-range-max: target-max,
            trend-direction: trend,
            change-percentage: change-pct,
            last-measured: stacks-block-height,
            clinical-significance: (assess-clinical-significance biomarker-type change-pct),
            alert-triggered: alert-needed
          }
        )
      )
      ;; First time recording this biomarker
      (map-set biomarker-data
        {patient-id: patient-id, biomarker-type: biomarker-type}
        {
          current-value: new-value,
          previous-value: new-value,
          target-range-min: target-min,
          target-range-max: target-max,
          trend-direction: "stable",
          change-percentage: u0,
          last-measured: stacks-block-height,
          clinical-significance: "baseline",
          alert-triggered: (or (< new-value target-min) (> new-value target-max))
        }
      )
    )
    (ok true)
  )
)

;; Create or update care plan
(define-public (create-care-plan
  (patient-id (string-ascii 64))
  (disease-type (string-ascii 32))
  (plan-type (string-ascii 32))
  (medications (string-ascii 512))
  (lifestyle-interventions (string-ascii 512))
  (monitoring-frequency uint)
  (target-outcomes (string-ascii 256))
  )
  (let 
    (
      (care-plan-id (var-get next-care-plan-id))
      (patient-profile (unwrap! (map-get? patient-disease-profiles {patient-id: patient-id}) ERR_PATIENT_NOT_FOUND))
    )
    (asserts! (is-valid-disease-type disease-type) ERR_INVALID_DISEASE_TYPE)
    (asserts! (and (>= monitoring-frequency u1) (<= monitoring-frequency u365)) (err u411))
    
    (map-set care-plans
      {care-plan-id: care-plan-id}
      {
        patient-id: patient-id,
        disease-type: disease-type,
        plan-type: plan-type,
        medications: medications,
        dosage-adjustments: "",
        lifestyle-interventions: lifestyle-interventions,
        monitoring-frequency: monitoring-frequency,
        follow-up-schedule: (generate-follow-up-schedule monitoring-frequency),
        target-outcomes: target-outcomes,
        effectiveness-score: u0,
        created-date: stacks-block-height,
        last-modified: stacks-block-height,
        status: "active"
      }
    )
    
    (var-set next-care-plan-id (+ care-plan-id u1))
    (ok care-plan-id)
  )
)

;; Record actual outcome for model validation
(define-public (record-actual-outcome
  (prediction-id uint)
  (actual-progression-score uint)
  (complications-occurred (string-ascii 256))
  (intervention-effectiveness uint)
  (patient-adherence uint)
  (notes (string-ascii 256))
  )
  (let 
    (
      (prediction (unwrap! (map-get? progression-predictions {prediction-id: prediction-id}) (err u412)))
      (predicted-score (get predicted-progression-score prediction))
      (accuracy (calculate-prediction-accuracy predicted-score actual-progression-score))
    )
    (asserts! (<= actual-progression-score MAX_PROGRESSION_SCORE) ERR_INVALID_SCORE)
    (asserts! (<= intervention-effectiveness u100) (err u413))
    (asserts! (<= patient-adherence u100) (err u414))
    
    (map-set actual-outcomes
      {prediction-id: prediction-id}
      {
        actual-progression-score: actual-progression-score,
        prediction-accuracy: accuracy,
        time-to-outcome: (- stacks-block-height (get prediction-date prediction)),
        complications-occurred: complications-occurred,
        intervention-effectiveness: intervention-effectiveness,
        patient-adherence: patient-adherence,
        outcome-recorded-date: stacks-block-height,
        notes: notes
      }
    )
    
    ;; Update model accuracy
    (unwrap-panic (update-model-accuracy accuracy))
    
    (ok true)
  )
)

;; Register healthcare provider
(define-public (register-provider
  (provider-name (string-ascii 128))
  (specialization (string-ascii 64))
  (license-number (string-ascii 32))
  (years-experience uint)
  )
  (begin
    (asserts! (<= years-experience u50) (err u415))
    
    (map-set healthcare-providers
      {provider-principal: tx-sender}
      {
        provider-name: provider-name,
        specialization: specialization,
        license-number: license-number,
        years-experience: years-experience,
        patient-count: u0,
        prediction-accuracy: u100,
        last-active: stacks-block-height,
        certification-status: true
      }
    )
    
    (ok true)
  )
)

;; read only functions

;; Get patient disease profile
(define-read-only (get-patient-profile (patient-id (string-ascii 64)))
  (map-get? patient-disease-profiles {patient-id: patient-id})
)

;; Get progression prediction
(define-read-only (get-prediction (prediction-id uint))
  (map-get? progression-predictions {prediction-id: prediction-id})
)

;; Get biomarker data
(define-read-only (get-biomarker-data (patient-id (string-ascii 64)) (biomarker-type (string-ascii 32)))
  (map-get? biomarker-data {patient-id: patient-id, biomarker-type: biomarker-type})
)

;; Get care plan
(define-read-only (get-care-plan (care-plan-id uint))
  (map-get? care-plans {care-plan-id: care-plan-id})
)

;; Get actual outcome
(define-read-only (get-actual-outcome (prediction-id uint))
  (map-get? actual-outcomes {prediction-id: prediction-id})
)

;; Get provider profile
(define-read-only (get-provider-profile (provider-principal principal))
  (map-get? healthcare-providers {provider-principal: provider-principal})
)

;; Get contract statistics
(define-read-only (get-contract-stats)
  {
    total-patients: (var-get total-patients),
    total-predictions: (var-get total-predictions),
    model-accuracy-rate: (var-get model-accuracy-rate),
    average-progression-score: (var-get average-progression-score),
    next-prediction-id: (var-get next-prediction-id),
    next-care-plan-id: (var-get next-care-plan-id)
  }
)

;; private functions

;; Validate disease type
(define-private (is-valid-disease-type (disease-type (string-ascii 32)))
  (or (is-eq disease-type DIABETES)
      (is-eq disease-type HYPERTENSION)
      (is-eq disease-type CARDIOVASCULAR)
      (is-eq disease-type COPD)
      (is-eq disease-type KIDNEY_DISEASE)
      (is-eq disease-type ARTHRITIS)
      (is-eq disease-type MENTAL_HEALTH)
      (is-eq disease-type CANCER))
)

;; Calculate current progression score
(define-private (calculate-current-progression-score (patient-profile (tuple (primary-disease (string-ascii 32)) (secondary-diseases (string-ascii 256)) (age uint) (gender (string-ascii 10)) (diagnosis-date uint) (genetic-risk-factors (string-ascii 256)) (lifestyle-factors (string-ascii 256)) (family-history (string-ascii 256)) (current-stage uint) (last-updated uint) (healthcare-provider principal))))
  (let 
    (
      (base-score (* (get current-stage patient-profile) u20))
      (age-factor (if (> (get age patient-profile) u65) u10 u0))
      (genetic-factor (if (> (len (get genetic-risk-factors patient-profile)) u0) u15 u0))
      (secondary-factor (if (> (len (get secondary-diseases patient-profile)) u0) u10 u0))
    )
    (+ base-score age-factor genetic-factor secondary-factor)
  )
)

;; Calculate predicted progression score
(define-private (calculate-predicted-progression-score (patient-profile (tuple (primary-disease (string-ascii 32)) (secondary-diseases (string-ascii 256)) (age uint) (gender (string-ascii 10)) (diagnosis-date uint) (genetic-risk-factors (string-ascii 256)) (lifestyle-factors (string-ascii 256)) (family-history (string-ascii 256)) (current-stage uint) (last-updated uint) (healthcare-provider principal))) (time-horizon uint))
  (let 
    (
      (current-score (calculate-current-progression-score patient-profile))
      (time-factor (/ time-horizon u12)) ;; Monthly progression
      (disease-factor (get-disease-progression-factor (get primary-disease patient-profile)))
      (lifestyle-modifier (calculate-lifestyle-modifier (get lifestyle-factors patient-profile)))
    )
    (let 
      (
        (predicted-increase (* time-factor disease-factor lifestyle-modifier))
        (predicted-score (+ current-score predicted-increase))
      )
      (if (> predicted-score MAX_PROGRESSION_SCORE) MAX_PROGRESSION_SCORE predicted-score)
    )
  )
)

;; Determine risk level based on score
(define-private (determine-risk-level (score uint))
  (if (>= score u80)
    RISK_CRITICAL
    (if (>= score u60)
      RISK_HIGH
      (if (>= score u40)
        RISK_MODERATE
        RISK_LOW)))
)

;; Calculate confidence score
(define-private (calculate-confidence-score (patient-profile (tuple (primary-disease (string-ascii 32)) (secondary-diseases (string-ascii 256)) (age uint) (gender (string-ascii 10)) (diagnosis-date uint) (genetic-risk-factors (string-ascii 256)) (lifestyle-factors (string-ascii 256)) (family-history (string-ascii 256)) (current-stage uint) (last-updated uint) (healthcare-provider principal))) (disease-type (string-ascii 32)))
  (let 
    (
      (base-confidence u80)
      (data-completeness (calculate-data-completeness patient-profile))
      (disease-specific-boost (if (is-eq (get primary-disease patient-profile) disease-type) u10 u0))
    )
    (+ base-confidence data-completeness disease-specific-boost)
  )
)

;; Calculate data completeness score
(define-private (calculate-data-completeness (patient-profile (tuple (primary-disease (string-ascii 32)) (secondary-diseases (string-ascii 256)) (age uint) (gender (string-ascii 10)) (diagnosis-date uint) (genetic-risk-factors (string-ascii 256)) (lifestyle-factors (string-ascii 256)) (family-history (string-ascii 256)) (current-stage uint) (last-updated uint) (healthcare-provider principal))))
  (let 
    (
      (genetic-data (if (> (len (get genetic-risk-factors patient-profile)) u0) u3 u0))
      (lifestyle-data (if (> (len (get lifestyle-factors patient-profile)) u0) u3 u0))
      (family-data (if (> (len (get family-history patient-profile)) u0) u2 u0))
      (secondary-data (if (> (len (get secondary-diseases patient-profile)) u0) u2 u0))
    )
    (+ genetic-data lifestyle-data family-data secondary-data)
  )
)

;; Get disease-specific progression factor
(define-private (get-disease-progression-factor (disease-type (string-ascii 32)))
  (if (is-eq disease-type DIABETES) u5
    (if (is-eq disease-type HYPERTENSION) u3
      (if (is-eq disease-type CARDIOVASCULAR) u7
        (if (is-eq disease-type COPD) u6
          (if (is-eq disease-type KIDNEY_DISEASE) u8
            (if (is-eq disease-type ARTHRITIS) u2
              (if (is-eq disease-type MENTAL_HEALTH) u3
                (if (is-eq disease-type CANCER) u10
                  u4))))))))  ;; Default
)

;; Calculate lifestyle modifier
(define-private (calculate-lifestyle-modifier (lifestyle-factors (string-ascii 256)))
  (if (> (len lifestyle-factors) u100)
    u2  ;; Good lifestyle data suggests better outcomes
    u3  ;; Default progression
  )
)

;; Identify key risk factors
(define-private (identify-key-risk-factors (patient-profile (tuple (primary-disease (string-ascii 32)) (secondary-diseases (string-ascii 256)) (age uint) (gender (string-ascii 10)) (diagnosis-date uint) (genetic-risk-factors (string-ascii 256)) (lifestyle-factors (string-ascii 256)) (family-history (string-ascii 256)) (current-stage uint) (last-updated uint) (healthcare-provider principal))))
  (let 
    (
      (age-risk (if (> (get age patient-profile) u65) "advanced-age" ""))
      (genetic-risk (if (> (len (get genetic-risk-factors patient-profile)) u0) "genetic-predisposition" ""))
      (stage-risk (if (>= (get current-stage patient-profile) STAGE_ADVANCED) "advanced-stage" ""))
    )
    (concat age-risk (concat " " (concat genetic-risk (concat " " stage-risk))))
  )
)

;; Predict complications
(define-private (predict-complications (patient-profile (tuple (primary-disease (string-ascii 32)) (secondary-diseases (string-ascii 256)) (age uint) (gender (string-ascii 10)) (diagnosis-date uint) (genetic-risk-factors (string-ascii 256)) (lifestyle-factors (string-ascii 256)) (family-history (string-ascii 256)) (current-stage uint) (last-updated uint) (healthcare-provider principal))) (predicted-score uint))
  (if (>= predicted-score u80)
    "severe-complications-likely"
    (if (>= predicted-score u60)
      "moderate-complications-possible"
      "low-complication-risk"))
)

;; Generate intervention recommendations
(define-private (generate-intervention-recommendations (risk-level uint) (disease-type (string-ascii 32)))
  (if (>= risk-level RISK_HIGH)
    "immediate-specialist-referral-intensive-monitoring"
    (if (is-eq risk-level RISK_MODERATE)
      "increased-monitoring-lifestyle-modifications"
      "routine-monitoring-preventive-care"))
)

;; Auto-generate care plan for high-risk patients
(define-private (auto-generate-care-plan (patient-id (string-ascii 64)) (disease-type (string-ascii 32)) (predicted-score uint))
  (let 
    (
      (care-plan-id (var-get next-care-plan-id))
    )
    (map-set care-plans
      {care-plan-id: care-plan-id}
      {
        patient-id: patient-id,
        disease-type: disease-type,
        plan-type: "high-risk-intensive",
        medications: "intensified-therapy-protocol",
        dosage-adjustments: "optimized-based-on-progression",
        lifestyle-interventions: "comprehensive-lifestyle-modification",
        monitoring-frequency: u7,  ;; Weekly
        follow-up-schedule: "weekly-monthly-quarterly",
        target-outcomes: "slow-progression-prevent-complications",
        effectiveness-score: u0,
        created-date: stacks-block-height,
        last-modified: stacks-block-height,
        status: "active"
      }
    )
    (var-set next-care-plan-id (+ care-plan-id u1))
    (ok care-plan-id)
  )
)

;; Calculate percentage change
(define-private (calculate-percentage-change (old-value uint) (new-value uint))
  (if (is-eq old-value u0)
    u0
    (if (> new-value old-value)
      (/ (* (- new-value old-value) u100) old-value)
      (/ (* (- old-value new-value) u100) old-value)))
)

;; Determine trend direction
(define-private (determine-trend-direction (old-value uint) (new-value uint))
  (if (> new-value (+ old-value u5))
    "increasing"
    (if (< new-value (- old-value u5))
      "decreasing"
      "stable"))
)

;; Assess clinical significance
(define-private (assess-clinical-significance (biomarker-type (string-ascii 32)) (change-percentage uint))
  (if (>= change-percentage BIOMARKER_CHANGE_THRESHOLD)
    "clinically-significant"
    (if (>= change-percentage u10)
      "noteworthy"
      "minimal-change"))
)

;; Generate follow-up schedule
(define-private (generate-follow-up-schedule (monitoring-frequency uint))
  (if (<= monitoring-frequency u7)
    "weekly-follow-up"
    (if (<= monitoring-frequency u30)
      "monthly-follow-up"
      "quarterly-follow-up"))
)

;; Calculate prediction accuracy
(define-private (calculate-prediction-accuracy (predicted uint) (actual uint))
  (let 
    (
      (difference (if (> predicted actual) (- predicted actual) (- actual predicted)))
      (accuracy-percentage (if (> predicted u0) 
                            (- u100 (/ (* difference u100) predicted))
                            u0))
    )
    (if (> accuracy-percentage u100) u100 accuracy-percentage)
  )
)

;; Update average progression score
(define-private (update-average-progression-score (new-score uint))
  (let 
    (
      (current-average (var-get average-progression-score))
      (total-pred-count (var-get total-predictions))
      (new-average (if (is-eq total-pred-count u0)
                    new-score
                    (/ (+ (* current-average total-pred-count) new-score) (+ total-pred-count u1))))
    )
    (var-set average-progression-score new-average)
    (ok true)
  )
)

;; Update model accuracy
(define-private (update-model-accuracy (new-accuracy uint))
  (let 
    (
      (current-accuracy (var-get model-accuracy-rate))
      (total-outcomes u1) ;; Simplified for this implementation
      (updated-accuracy (if (is-eq current-accuracy u0)
                          new-accuracy
                          (/ (+ current-accuracy new-accuracy) u2)))
    )
    (var-set model-accuracy-rate updated-accuracy)
    (ok true)
  )
)
