;; Fuel Pump Inspection Contract
;; Manages inspection and calibration of fuel dispensers

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-PUMP (err u201))
(define-constant ERR-INVALID-VOLUME (err u202))
(define-constant ERR-INSPECTION-FAILED (err u203))
(define-constant ERR-INSPECTOR-NOT-FOUND (err u204))

;; Data Variables
(define-data-var next-pump-id uint u1)
(define-data-var next-inspection-id uint u1)

;; Data Maps
(define-map fuel-pumps
  { pump-id: uint }
  {
    owner: principal,
    station-name: (string-ascii 100),
    location: (string-ascii 100),
    pump-number: uint,
    fuel-type: (string-ascii 20),
    installation-date: uint,
    manufacturer: (string-ascii 50),
    model: (string-ascii 50),
    status: (string-ascii 20)
  }
)

(define-map pump-inspections
  { inspection-id: uint }
  {
    pump-id: uint,
    inspector: principal,
    inspection-date: uint,
    test-volume: uint,
    measured-volume: uint,
    temperature: uint,
    pressure: uint,
    flow-rate: uint,
    accuracy-percentage: uint,
    passed: bool,
    next-inspection-due: uint,
    violations: (string-ascii 200)
  }
)

(define-map pump-status
  { pump-id: uint }
  {
    last-inspection: uint,
    next-due: uint,
    certified: bool,
    violation-count: uint,
    sealed: bool
  }
)

(define-map inspectors
  { inspector-id: principal }
  {
    name: (string-ascii 50),
    license-number: (string-ascii 20),
    certification-date: uint,
    active: bool
  }
)

;; Public Functions

;; Register a new fuel pump
(define-public (register-pump (owner principal) (station-name (string-ascii 100)) (location (string-ascii 100)) (pump-number uint) (fuel-type (string-ascii 20)) (manufacturer (string-ascii 50)) (model (string-ascii 50)))
  (let ((pump-id (var-get next-pump-id)))
    (asserts! (> pump-number u0) ERR-INVALID-PUMP)
    (map-set fuel-pumps
      { pump-id: pump-id }
      {
        owner: owner,
        station-name: station-name,
        location: location,
        pump-number: pump-number,
        fuel-type: fuel-type,
        installation-date: block-height,
        manufacturer: manufacturer,
        model: model,
        status: "registered"
      }
    )
    (map-set pump-status
      { pump-id: pump-id }
      {
        last-inspection: u0,
        next-due: (+ block-height u52560), ;; One year
        certified: false,
        violation-count: u0,
        sealed: false
      }
    )
    (var-set next-pump-id (+ pump-id u1))
    (ok pump-id)
  )
)

;; Register an inspector
(define-public (register-inspector (inspector principal) (name (string-ascii 50)) (license-number (string-ascii 20)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set inspectors
      { inspector-id: inspector }
      {
        name: name,
        license-number: license-number,
        certification-date: block-height,
        active: true
      }
    )
    (ok true)
  )
)

;; Perform pump inspection
(define-public (inspect-pump (pump-id uint) (test-volume uint) (measured-volume uint) (temperature uint) (pressure uint) (flow-rate uint) (violations (string-ascii 200)))
  (let (
    (inspection-id (var-get next-inspection-id))
    (pump-info (unwrap! (map-get? fuel-pumps { pump-id: pump-id }) ERR-INVALID-PUMP))
    (inspector-info (unwrap! (map-get? inspectors { inspector-id: tx-sender }) ERR-INSPECTOR-NOT-FOUND))
    (accuracy (calculate-volume-accuracy test-volume measured-volume))
    (passed (and (>= accuracy u99) (< temperature u100) (> pressure u10))) ;; 99% accuracy, temp < 100F, pressure > 10 PSI
  )
    (asserts! (get active inspector-info) ERR-NOT-AUTHORIZED)
    (asserts! (> test-volume u0) ERR-INVALID-VOLUME)
    (map-set pump-inspections
      { inspection-id: inspection-id }
      {
        pump-id: pump-id,
        inspector: tx-sender,
        inspection-date: block-height,
        test-volume: test-volume,
        measured-volume: measured-volume,
        temperature: temperature,
        pressure: pressure,
        flow-rate: flow-rate,
        accuracy-percentage: accuracy,
        passed: passed,
        next-inspection-due: (+ block-height u26280), ;; 6 months
        violations: violations
      }
    )
    (map-set pump-status
      { pump-id: pump-id }
      {
        last-inspection: block-height,
        next-due: (+ block-height u26280),
        certified: passed,
        violation-count: (if passed u0 (+ (default-to u0 (get violation-count (map-get? pump-status { pump-id: pump-id }))) u1)),
        sealed: passed
      }
    )
    (var-set next-inspection-id (+ inspection-id u1))
    (ok inspection-id)
  )
)

;; Seal pump after passing inspection
(define-public (seal-pump (pump-id uint))
  (let (
    (status (unwrap! (map-get? pump-status { pump-id: pump-id }) ERR-INVALID-PUMP))
    (inspector-info (unwrap! (map-get? inspectors { inspector-id: tx-sender }) ERR-INSPECTOR-NOT-FOUND))
  )
    (asserts! (get active inspector-info) ERR-NOT-AUTHORIZED)
    (asserts! (get certified status) ERR-INSPECTION-FAILED)
    (map-set pump-status
      { pump-id: pump-id }
      (merge status { sealed: true })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get pump information
(define-read-only (get-pump (pump-id uint))
  (map-get? fuel-pumps { pump-id: pump-id })
)

;; Get pump status
(define-read-only (get-pump-status (pump-id uint))
  (map-get? pump-status { pump-id: pump-id })
)

;; Get inspection record
(define-read-only (get-inspection (inspection-id uint))
  (map-get? pump-inspections { inspection-id: inspection-id })
)

;; Check if pump is certified and sealed
(define-read-only (is-pump-certified (pump-id uint))
  (match (map-get? pump-status { pump-id: pump-id })
    status (and (get certified status) (get sealed status) (< block-height (get next-due status)))
    false
  )
)

;; Private Functions

;; Calculate volume accuracy percentage
(define-private (calculate-volume-accuracy (test-volume uint) (measured-volume uint))
  (if (> test-volume u0)
    (let ((error (if (>= test-volume measured-volume)
                   (- test-volume measured-volume)
                   (- measured-volume test-volume))))
      (- u100 (/ (* error u100) test-volume))
    )
    u0
  )
)
