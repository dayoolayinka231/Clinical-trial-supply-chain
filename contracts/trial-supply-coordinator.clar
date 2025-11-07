;; title: trial-supply-coordinator
;; version: 1.0.0
;; summary: Pharmaceutical research platform managing investigational drug distribution, temperature monitoring, and inventory tracking
;; description: Distribute investigational drugs, monitor storage temperatures, track inventory, coordinate shipments, and ensure protocol compliance

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-temp-excursion (err u103))
(define-constant err-expired (err u104))
(define-constant err-insufficient-inventory (err u105))
(define-constant err-site-not-approved (err u106))
(define-constant err-invalid-status (err u107))
(define-constant err-already-delivered (err u108))

;; Shipment status constants
(define-constant status-pending u1)
(define-constant status-in-transit u2)
(define-constant status-delivered u3)
(define-constant status-cancelled u4)

;; data vars
(define-data-var drug-counter uint u0)
(define-data-var shipment-counter uint u0)
(define-data-var site-counter uint u0)
(define-data-var temp-log-counter uint u0)
(define-data-var deviation-counter uint u0)
(define-data-var min-temp-celsius int -20)
(define-data-var max-temp-celsius int 25)

;; data maps
;; Drug product registry
(define-map drug-products
  { drug-id: uint }
  {
    product-name: (string-ascii 100),
    lot-number: (string-ascii 50),
    manufacture-date: uint,
    expiration-date: uint,
    dosage-form: (string-ascii 50),
    strength: (string-ascii 30),
    requires-cold-chain: bool,
    registered-by: principal,
    registered-block: uint,
    total-quantity: uint
  }
)

;; Clinical sites
(define-map clinical-sites
  { site-id: uint }
  {
    site-name: (string-ascii 100),
    location: (string-ascii 200),
    principal-investigator: principal,
    approved: bool,
    approval-date: uint,
    total-shipments-received: uint,
    compliance-score: uint
  }
)

;; Shipments
(define-map shipments
  { shipment-id: uint }
  {
    drug-id: uint,
    from-location: (string-ascii 200),
    to-site-id: uint,
    quantity: uint,
    shipped-block: uint,
    estimated-delivery-block: uint,
    actual-delivery-block: uint,
    status: uint,
    courier: (string-ascii 100),
    tracking-number: (string-ascii 50),
    created-by: principal,
    received-by: (optional principal)
  }
)

;; Site inventory
(define-map site-inventory
  { site-id: uint, drug-id: uint }
  {
    quantity-available: uint,
    quantity-dispensed: uint,
    quantity-wasted: uint,
    last-updated-block: uint,
    reorder-threshold: uint,
    needs-reorder: bool
  }
)

;; Temperature logs
(define-map temperature-logs
  { log-id: uint }
  {
    site-id: uint,
    drug-id: uint,
    temperature-celsius: int,
    recorded-block: uint,
    recorder: principal,
    storage-location: (string-ascii 100),
    within-range: bool,
    notes-hash: (optional (string-ascii 64))
  }
)

;; Protocol deviations
(define-map deviations
  { deviation-id: uint }
  {
    deviation-type: (string-ascii 100),
    description: (string-ascii 500),
    site-id: uint,
    drug-id: uint,
    reported-block: uint,
    reporter: principal,
    severity: uint,
    resolved: bool,
    resolution-block: uint,
    resolution-notes: (optional (string-ascii 200))
  }
)

;; Drug accountability
(define-map accountability-records
  { record-id: uint }
  {
    site-id: uint,
    drug-id: uint,
    patient-id-hash: (string-ascii 64),
    quantity-dispensed: uint,
    dispensing-date: uint,
    dispensed-by: principal,
    protocol-visit: (string-ascii 50)
  }
)

;; public functions

;; Register investigational drug product
(define-public (register-drug-product 
  (product-name (string-ascii 100)) 
  (lot-number (string-ascii 50)) 
  (manufacture-date uint) 
  (expiration-date uint) 
  (dosage-form (string-ascii 50)) 
  (strength (string-ascii 30)) 
  (requires-cold-chain bool) 
  (total-quantity uint))
  (let
    (
      (drug-id (+ (var-get drug-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> expiration-date manufacture-date) err-expired)
    
    (map-set drug-products
      { drug-id: drug-id }
      {
        product-name: product-name,
        lot-number: lot-number,
        manufacture-date: manufacture-date,
        expiration-date: expiration-date,
        dosage-form: dosage-form,
        strength: strength,
        requires-cold-chain: requires-cold-chain,
        registered-by: tx-sender,
        registered-block: block-height,
        total-quantity: total-quantity
      }
    )
    (var-set drug-counter drug-id)
    (ok drug-id)
  )
)

;; Approve clinical site
(define-public (approve-site 
  (site-name (string-ascii 100)) 
  (location (string-ascii 200)) 
  (principal-investigator principal))
  (let
    (
      (site-id (+ (var-get site-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set clinical-sites
      { site-id: site-id }
      {
        site-name: site-name,
        location: location,
        principal-investigator: principal-investigator,
        approved: true,
        approval-date: block-height,
        total-shipments-received: u0,
        compliance-score: u100
      }
    )
    (var-set site-counter site-id)
    (ok site-id)
  )
)

;; Create shipment
(define-public (create-shipment 
  (drug-id uint) 
  (from-location (string-ascii 200)) 
  (to-site-id uint) 
  (quantity uint) 
  (estimated-delivery-block uint) 
  (courier (string-ascii 100)) 
  (tracking-number (string-ascii 50)))
  (let
    (
      (shipment-id (+ (var-get shipment-counter) u1))
      (drug (unwrap! (map-get? drug-products { drug-id: drug-id }) err-not-found))
      (site (unwrap! (map-get? clinical-sites { site-id: to-site-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get approved site) err-site-not-approved)
    (asserts! (> estimated-delivery-block block-height) err-invalid-status)
    
    (map-set shipments
      { shipment-id: shipment-id }
      {
        drug-id: drug-id,
        from-location: from-location,
        to-site-id: to-site-id,
        quantity: quantity,
        shipped-block: block-height,
        estimated-delivery-block: estimated-delivery-block,
        actual-delivery-block: u0,
        status: status-in-transit,
        courier: courier,
        tracking-number: tracking-number,
        created-by: tx-sender,
        received-by: none
      }
    )
    (var-set shipment-counter shipment-id)
    (ok shipment-id)
  )
)

;; Record shipment delivery
(define-public (record-shipment-delivery (shipment-id uint))
  (let
    (
      (shipment (unwrap! (map-get? shipments { shipment-id: shipment-id }) err-not-found))
      (site (unwrap! (map-get? clinical-sites { site-id: (get to-site-id shipment) }) err-not-found))
      (current-inventory (default-to 
        { quantity-available: u0, quantity-dispensed: u0, quantity-wasted: u0, last-updated-block: u0, reorder-threshold: u10, needs-reorder: false }
        (map-get? site-inventory { site-id: (get to-site-id shipment), drug-id: (get drug-id shipment) })
      ))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get principal-investigator site))) err-unauthorized)
    (asserts! (is-eq (get status shipment) status-in-transit) err-invalid-status)
    
    ;; Update shipment status
    (map-set shipments
      { shipment-id: shipment-id }
      (merge shipment 
        { 
          status: status-delivered,
          actual-delivery-block: block-height,
          received-by: (some tx-sender)
        }
      )
    )
    
    ;; Update site inventory
    (map-set site-inventory
      { site-id: (get to-site-id shipment), drug-id: (get drug-id shipment) }
      (merge current-inventory
        { 
          quantity-available: (+ (get quantity-available current-inventory) (get quantity shipment)),
          last-updated-block: block-height
        }
      )
    )
    
    ;; Update site stats
    (map-set clinical-sites
      { site-id: (get to-site-id shipment) }
      (merge site { total-shipments-received: (+ (get total-shipments-received site) u1) })
    )
    
    (ok true)
  )
)

;; Log temperature reading
(define-public (log-temperature-reading 
  (site-id uint) 
  (drug-id uint) 
  (temperature-celsius int) 
  (storage-location (string-ascii 100)) 
  (notes-hash (optional (string-ascii 64))))
  (let
    (
      (log-id (+ (var-get temp-log-counter) u1))
      (site (unwrap! (map-get? clinical-sites { site-id: site-id }) err-not-found))
      (drug (unwrap! (map-get? drug-products { drug-id: drug-id }) err-not-found))
      (within-range (and 
        (>= temperature-celsius (var-get min-temp-celsius)) 
        (<= temperature-celsius (var-get max-temp-celsius))
      ))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get principal-investigator site))) err-unauthorized)
    
    (map-set temperature-logs
      { log-id: log-id }
      {
        site-id: site-id,
        drug-id: drug-id,
        temperature-celsius: temperature-celsius,
        recorded-block: block-height,
        recorder: tx-sender,
        storage-location: storage-location,
        within-range: within-range,
        notes-hash: notes-hash
      }
    )
    (var-set temp-log-counter log-id)
    
    ;; Auto-report deviation if temperature out of range
    (if (not within-range)
      (begin
        (unwrap! (report-deviation 
          "Temperature Excursion"
          "Recorded temperature outside acceptable range"
          site-id
          drug-id
          u3
        ) (err u999))
        u0
      )
      u0
    )
    
    (ok log-id)
  )
)

;; Report protocol deviation
(define-public (report-deviation 
  (deviation-type (string-ascii 100)) 
  (description (string-ascii 500)) 
  (site-id uint) 
  (drug-id uint) 
  (severity uint))
  (let
    (
      (deviation-id (+ (var-get deviation-counter) u1))
    )
    (map-set deviations
      { deviation-id: deviation-id }
      {
        deviation-type: deviation-type,
        description: description,
        site-id: site-id,
        drug-id: drug-id,
        reported-block: block-height,
        reporter: tx-sender,
        severity: severity,
        resolved: false,
        resolution-block: u0,
        resolution-notes: none
      }
    )
    (var-set deviation-counter deviation-id)
    (ok deviation-id)
  )
)

;; Update inventory (dispense, waste, etc.)
(define-public (update-inventory 
  (site-id uint) 
  (drug-id uint) 
  (quantity-change-available int) 
  (quantity-change-dispensed int) 
  (quantity-change-wasted int))
  (let
    (
      (site (unwrap! (map-get? clinical-sites { site-id: site-id }) err-not-found))
      (current-inventory (unwrap! (map-get? site-inventory { site-id: site-id, drug-id: drug-id }) err-not-found))
      (new-available (if (< quantity-change-available 0)
        (- (get quantity-available current-inventory) (to-uint (* -1 quantity-change-available)))
        (+ (get quantity-available current-inventory) (to-uint quantity-change-available))
      ))
      (new-dispensed (if (< quantity-change-dispensed 0)
        (- (get quantity-dispensed current-inventory) (to-uint (* -1 quantity-change-dispensed)))
        (+ (get quantity-dispensed current-inventory) (to-uint quantity-change-dispensed))
      ))
      (new-wasted (if (< quantity-change-wasted 0)
        (- (get quantity-wasted current-inventory) (to-uint (* -1 quantity-change-wasted)))
        (+ (get quantity-wasted current-inventory) (to-uint quantity-change-wasted))
      ))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get principal-investigator site))) err-unauthorized)
    
    (map-set site-inventory
      { site-id: site-id, drug-id: drug-id }
      (merge current-inventory
        { 
          quantity-available: new-available,
          quantity-dispensed: new-dispensed,
          quantity-wasted: new-wasted,
          last-updated-block: block-height,
          needs-reorder: (< new-available (get reorder-threshold current-inventory))
        }
      )
    )
    (ok true)
  )
)

;; Update temperature thresholds
(define-public (update-temperature-threshold (min-temp int) (max-temp int))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (< min-temp max-temp) err-invalid-status)
    (var-set min-temp-celsius min-temp)
    (var-set max-temp-celsius max-temp)
    (ok true)
  )
)

;; Resolve deviation
(define-public (resolve-deviation (deviation-id uint) (resolution-notes (string-ascii 200)))
  (let
    (
      (deviation (unwrap! (map-get? deviations { deviation-id: deviation-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (get resolved deviation)) err-invalid-status)
    
    (map-set deviations
      { deviation-id: deviation-id }
      (merge deviation
        { 
          resolved: true,
          resolution-block: block-height,
          resolution-notes: (some resolution-notes)
        }
      )
    )
    (ok true)
  )
)

;; read only functions

(define-read-only (get-drug-details (drug-id uint))
  (ok (map-get? drug-products { drug-id: drug-id }))
)

(define-read-only (get-site-info (site-id uint))
  (ok (map-get? clinical-sites { site-id: site-id }))
)

(define-read-only (get-shipment-status (shipment-id uint))
  (ok (map-get? shipments { shipment-id: shipment-id }))
)

(define-read-only (get-site-inventory (site-id uint) (drug-id uint))
  (ok (map-get? site-inventory { site-id: site-id, drug-id: drug-id }))
)

(define-read-only (get-temperature-log (log-id uint))
  (ok (map-get? temperature-logs { log-id: log-id }))
)

(define-read-only (get-deviation-details (deviation-id uint))
  (ok (map-get? deviations { deviation-id: deviation-id }))
)

(define-read-only (get-temperature-thresholds)
  (ok { min: (var-get min-temp-celsius), max: (var-get max-temp-celsius) })
)

(define-read-only (get-drug-counter)
  (ok (var-get drug-counter))
)

(define-read-only (get-shipment-counter)
  (ok (var-get shipment-counter))
)

(define-read-only (get-site-counter)
  (ok (var-get site-counter))
)

(define-read-only (get-temp-log-counter)
  (ok (var-get temp-log-counter))
)

(define-read-only (get-deviation-counter)
  (ok (var-get deviation-counter))
)

