;; Legal Defense Contract
;; c

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-CASE-NOT-FOUND (err u301))
(define-constant ERR-CASE-EXISTS (err u302))
(define-constant ERR-INVALID-INPUT (err u303))
(define-constant ERR-CASE-CLOSED (err u304))
(define-constant ERR-INSUFFICIENT-FUNDS (err u305))

;; Data Variables
(define-data-var next-case-id uint u1)

;; Data Maps
(define-map legal-cases
  { case-id: uint }
  {
    product-id: uint,
    manufacturer: principal,
    claimant: principal,
    claim-type: (string-ascii 50),
    claim-amount: uint,
    case-status: (string-ascii 20),
    filing-date: uint,
    resolution-date: uint,
    settlement-amount: uint,
    defense-cost: uint
  }
)

(define-map case-timeline
  { case-id: uint, event-id: uint }
  {
    event-type: (string-ascii 50),
    event-date: uint,
    description: (string-ascii 200),
    cost-impact: uint
  }
)

(define-map settlement-funds
  { case-id: uint }
  {
    escrowed-amount: uint,
    released-amount: uint,
    remaining-balance: uint
  }
)

(define-map defense-attorneys
  { case-id: uint }
  {
    attorney-firm: (string-ascii 100),
    hourly-rate: uint,
    hours-billed: uint,
    total-fees: uint,
    case-outcome: (string-ascii 50)
  }
)

;; Public Functions

;; File new legal case
(define-public (file-legal-case
  (product-id uint)
  (claimant principal)
  (claim-type (string-ascii 50))
  (claim-amount uint))
  (let
    (
      (case-id (var-get next-case-id))
      (manufacturer tx-sender)
    )
    (asserts! (> product-id u0) ERR-INVALID-INPUT)
    (asserts! (> (len claim-type) u0) ERR-INVALID-INPUT)
    (asserts! (> claim-amount u0) ERR-INVALID-INPUT)

    (map-set legal-cases
      { case-id: case-id }
      {
        product-id: product-id,
        manufacturer: manufacturer,
        claimant: claimant,
        claim-type: claim-type,
        claim-amount: claim-amount,
        case-status: "filed",
        filing-date: block-height,
        resolution-date: u0,
        settlement-amount: u0,
        defense-cost: u0
      }
    )

    ;; Initialize settlement funds
    (map-set settlement-funds
      { case-id: case-id }
      {
        escrowed-amount: u0,
        released-amount: u0,
        remaining-balance: u0
      }
    )

    (var-set next-case-id (+ case-id u1))
    (ok case-id)
  )
)

;; Assign defense attorney
(define-public (assign-defense-attorney
  (case-id uint)
  (attorney-firm (string-ascii 100))
  (hourly-rate uint))
  (let
    (
      (case (unwrap! (map-get? legal-cases { case-id: case-id }) ERR-CASE-NOT-FOUND))
    )
    (asserts! (is-eq (get manufacturer case) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> (len attorney-firm) u0) ERR-INVALID-INPUT)
    (asserts! (> hourly-rate u0) ERR-INVALID-INPUT)

    (map-set defense-attorneys
      { case-id: case-id }
      {
        attorney-firm: attorney-firm,
        hourly-rate: hourly-rate,
        hours-billed: u0,
        total-fees: u0,
        case-outcome: "pending"
      }
    )

    (ok true)
  )
)

;; Add case timeline event
(define-public (add-case-event
  (case-id uint)
  (event-id uint)
  (event-type (string-ascii 50))
  (description (string-ascii 200))
  (cost-impact uint))
  (let
    (
      (case (unwrap! (map-get? legal-cases { case-id: case-id }) ERR-CASE-NOT-FOUND))
    )
    (asserts! (is-eq (get manufacturer case) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> (len event-type) u0) ERR-INVALID-INPUT)

    (map-set case-timeline
      { case-id: case-id, event-id: event-id }
      {
        event-type: event-type,
        event-date: block-height,
        description: description,
        cost-impact: cost-impact
      }
    )

    (ok true)
  )
)

;; Escrow settlement funds
(define-public (escrow-settlement-funds (case-id uint) (amount uint))
  (let
    (
      (case (unwrap! (map-get? legal-cases { case-id: case-id }) ERR-CASE-NOT-FOUND))
      (current-funds (default-to { escrowed-amount: u0, released-amount: u0, remaining-balance: u0 }
                                 (map-get? settlement-funds { case-id: case-id })))
    )
    (asserts! (is-eq (get manufacturer case) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-INPUT)

    (map-set settlement-funds
      { case-id: case-id }
      {
        escrowed-amount: (+ (get escrowed-amount current-funds) amount),
        released-amount: (get released-amount current-funds),
        remaining-balance: (+ (get remaining-balance current-funds) amount)
      }
    )

    (ok true)
  )
)

;; Settle case
(define-public (settle-case (case-id uint) (settlement-amount uint))
  (let
    (
      (case (unwrap! (map-get? legal-cases { case-id: case-id }) ERR-CASE-NOT-FOUND))
      (funds (unwrap! (map-get? settlement-funds { case-id: case-id }) ERR-INSUFFICIENT-FUNDS))
    )
    (asserts! (is-eq (get manufacturer case) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (>= (get remaining-balance funds) settlement-amount) ERR-INSUFFICIENT-FUNDS)

    ;; Update case status
    (map-set legal-cases
      { case-id: case-id }
      (merge case {
        case-status: "settled",
        resolution-date: block-height,
        settlement-amount: settlement-amount
      })
    )

    ;; Update settlement funds
    (map-set settlement-funds
      { case-id: case-id }
      (merge funds {
        released-amount: (+ (get released-amount funds) settlement-amount),
        remaining-balance: (- (get remaining-balance funds) settlement-amount)
      })
    )

    (ok true)
  )
)

;; Update defense costs
(define-public (update-defense-costs (case-id uint) (hours-billed uint))
  (let
    (
      (case (unwrap! (map-get? legal-cases { case-id: case-id }) ERR-CASE-NOT-FOUND))
      (attorney (unwrap! (map-get? defense-attorneys { case-id: case-id }) ERR-INVALID-INPUT))
      (total-fees (* hours-billed (get hourly-rate attorney)))
    )
    (asserts! (is-eq (get manufacturer case) tx-sender) ERR-NOT-AUTHORIZED)

    (map-set defense-attorneys
      { case-id: case-id }
      (merge attorney {
        hours-billed: hours-billed,
        total-fees: total-fees
      })
    )

    ;; Update case defense cost
    (map-set legal-cases
      { case-id: case-id }
      (merge case { defense-cost: total-fees })
    )

    (ok true)
  )
)

;; Read-only Functions

;; Get legal case details
(define-read-only (get-legal-case (case-id uint))
  (map-get? legal-cases { case-id: case-id })
)

;; Get case timeline event
(define-read-only (get-case-event (case-id uint) (event-id uint))
  (map-get? case-timeline { case-id: case-id, event-id: event-id })
)

;; Get settlement funds status
(define-read-only (get-settlement-funds (case-id uint))
  (map-get? settlement-funds { case-id: case-id })
)

;; Get defense attorney info
(define-read-only (get-defense-attorney (case-id uint))
  (map-get? defense-attorneys { case-id: case-id })
)

;; Calculate total case cost
(define-read-only (calculate-total-case-cost (case-id uint))
  (match (map-get? legal-cases { case-id: case-id })
    case (ok (+ (get settlement-amount case) (get defense-cost case)))
    ERR-CASE-NOT-FOUND
  )
)
