;; Healthcare Waste Management Consulting
;; Tracks waste stream analysis, compliance guidance, cost reduction, and training

(define-data-var consultant principal tx-sender)
(define-data-var stream-counter uint u0)
(define-data-var recommendation-counter uint u0)

(define-map facilities
  { facility-id: uint }
  {
    name: (string-ascii 100),
    waste-types: (list 10 (string-ascii 30)),
    monthly-volume: uint,
    active: bool
  }
)

(define-map waste-streams
  { stream-id: uint }
  {
    facility-id: uint,
    waste-category: (string-ascii 50),
    volume: uint,
    disposal-cost: uint,
    compliance-status: bool
  }
)

(define-map recommendations
  { recommendation-id: uint }
  {
    facility-id: uint,
    category: (string-ascii 50),
    potential-savings: uint,
    description: (string-ascii 200),
    implemented: bool
  }
)

(define-map training-sessions
  { facility-id: uint, date: uint }
  {
    topic: (string-ascii 100),
    participants: uint,
    compliance-area: (string-ascii 50)
  }
)

(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-EXISTS (err u102))

(define-public (register-facility (facility-id uint) (name (string-ascii 100)) (waste-types (list 10 (string-ascii 30))) (monthly-volume uint))
  (begin
    (asserts! (is-eq tx-sender (var-get consultant)) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? facilities { facility-id: facility-id })) ERR-EXISTS)
    (ok (map-set facilities { facility-id: facility-id } { name: name, waste-types: waste-types, monthly-volume: monthly-volume, active: true }))
  )
)

(define-public (analyze-waste-stream (facility-id uint) (waste-category (string-ascii 50)) (volume uint) (disposal-cost uint) (compliance-status bool))
  (let
    (
      (facility (unwrap! (map-get? facilities { facility-id: facility-id }) ERR-NOT-FOUND))
      (stream-id (var-get stream-counter))
    )
    (asserts! (is-eq tx-sender (var-get consultant)) ERR-NOT-AUTHORIZED)
    (asserts! (get active facility) ERR-NOT-FOUND)
    (map-set waste-streams { stream-id: stream-id } { facility-id: facility-id, waste-category: waste-category, volume: volume, disposal-cost: disposal-cost, compliance-status: compliance-status })
    (var-set stream-counter (+ stream-id u1))
    (ok stream-id)
  )
)

(define-public (add-recommendation (facility-id uint) (category (string-ascii 50)) (potential-savings uint) (description (string-ascii 200)))
  (let
    (
      (facility (unwrap! (map-get? facilities { facility-id: facility-id }) ERR-NOT-FOUND))
      (recommendation-id (var-get recommendation-counter))
    )
    (asserts! (is-eq tx-sender (var-get consultant)) ERR-NOT-AUTHORIZED)
    (asserts! (get active facility) ERR-NOT-FOUND)
    (map-set recommendations { recommendation-id: recommendation-id } { facility-id: facility-id, category: category, potential-savings: potential-savings, description: description, implemented: false })
    (var-set recommendation-counter (+ recommendation-id u1))
    (ok recommendation-id)
  )
)

(define-public (mark-recommendation-implemented (recommendation-id uint))
  (let
    (
      (recommendation (unwrap! (map-get? recommendations { recommendation-id: recommendation-id }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (var-get consultant)) ERR-NOT-AUTHORIZED)
    (ok (map-set recommendations { recommendation-id: recommendation-id } (merge recommendation { implemented: true })))
  )
)

(define-public (record-training (facility-id uint) (date uint) (topic (string-ascii 100)) (participants uint) (compliance-area (string-ascii 50)))
  (let
    (
      (facility (unwrap! (map-get? facilities { facility-id: facility-id }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (var-get consultant)) ERR-NOT-AUTHORIZED)
    (asserts! (get active facility) ERR-NOT-FOUND)
    (ok (map-set training-sessions { facility-id: facility-id, date: date } { topic: topic, participants: participants, compliance-area: compliance-area }))
  )
)

(define-read-only (get-facility (facility-id uint)) (ok (map-get? facilities { facility-id: facility-id })))
(define-read-only (get-waste-stream (stream-id uint)) (ok (map-get? waste-streams { stream-id: stream-id })))
(define-read-only (get-recommendation (recommendation-id uint)) (ok (map-get? recommendations { recommendation-id: recommendation-id })))
(define-read-only (get-training (facility-id uint) (date uint)) (ok (map-get? training-sessions { facility-id: facility-id, date: date })))
(define-read-only (get-consultant) (ok (var-get consultant)))

