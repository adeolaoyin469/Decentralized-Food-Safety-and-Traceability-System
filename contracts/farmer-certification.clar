;; Farmer Certification Contract
;; Validates organic, pesticide-free, and other farming certifications

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-FARMER-NOT-FOUND (err u101))
(define-constant ERR-CERTIFICATION-EXPIRED (err u102))
(define-constant ERR-INVALID-CERTIFICATION-TYPE (err u103))
(define-constant ERR-ALREADY-CERTIFIED (err u104))
(define-constant ERR-INVALID-INPUT (err u105))

;; Data Variables
(define-data-var next-farmer-id uint u1)
(define-data-var contract-paused bool false)

;; Data Maps
(define-map farmers
  { farmer-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    location: (string-ascii 200),
    registration-block: uint,
    active: bool
  }
)

(define-map certifications
  { farmer-id: uint, cert-type: (string-ascii 50) }
  {
    issuer: (string-ascii 100),
    issue-block: uint,
    expiry-block: uint,
    verified: bool,
    verification-block: uint
  }
)

(define-map farmer-by-owner
  { owner: principal }
  { farmer-id: uint }
)

;; Authorization check
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

;; Register a new farmer
(define-public (register-farmer (name (string-ascii 100)) (location (string-ascii 200)))
  (let
    (
      (farmer-id (var-get next-farmer-id))
      (current-block block-height)
    )
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len location) u0) ERR-INVALID-INPUT)
    (asserts! (is-none (map-get? farmer-by-owner { owner: tx-sender })) ERR-ALREADY-CERTIFIED)

    (map-set farmers
      { farmer-id: farmer-id }
      {
        owner: tx-sender,
        name: name,
        location: location,
        registration-block: current-block,
        active: true
      }
    )

    (map-set farmer-by-owner
      { owner: tx-sender }
      { farmer-id: farmer-id }
    )

    (var-set next-farmer-id (+ farmer-id u1))
    (ok farmer-id)
  )
)

;; Add certification to a farmer
(define-public (add-certification
  (farmer-id uint)
  (cert-type (string-ascii 50))
  (issuer (string-ascii 100))
  (expiry-block uint))
  (let
    (
      (farmer (unwrap! (map-get? farmers { farmer-id: farmer-id }) ERR-FARMER-NOT-FOUND))
      (current-block block-height)
    )
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (or (is-contract-owner) (is-eq tx-sender (get owner farmer))) ERR-NOT-AUTHORIZED)
    (asserts! (> expiry-block current-block) ERR-CERTIFICATION-EXPIRED)
    (asserts! (> (len cert-type) u0) ERR-INVALID-INPUT)
    (asserts! (> (len issuer) u0) ERR-INVALID-INPUT)

    (map-set certifications
      { farmer-id: farmer-id, cert-type: cert-type }
      {
        issuer: issuer,
        issue-block: current-block,
        expiry-block: expiry-block,
        verified: false,
        verification-block: u0
      }
    )
    (ok true)
  )
)

;; Verify a certification (admin only)
(define-public (verify-certification (farmer-id uint) (cert-type (string-ascii 50)))
  (let
    (
      (cert (unwrap! (map-get? certifications { farmer-id: farmer-id, cert-type: cert-type }) ERR-INVALID-CERTIFICATION-TYPE))
      (current-block block-height)
    )
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (> (get expiry-block cert) current-block) ERR-CERTIFICATION-EXPIRED)

    (map-set certifications
      { farmer-id: farmer-id, cert-type: cert-type }
      (merge cert { verified: true, verification-block: current-block })
    )
    (ok true)
  )
)

;; Check if farmer has valid certification
(define-read-only (has-valid-certification (farmer-id uint) (cert-type (string-ascii 50)))
  (match (map-get? certifications { farmer-id: farmer-id, cert-type: cert-type })
    cert (let
      (
        (current-block block-height)
      )
      (and
        (get verified cert)
        (> (get expiry-block cert) current-block)
      )
    )
    false
  )
)

;; Get farmer information
(define-read-only (get-farmer (farmer-id uint))
  (map-get? farmers { farmer-id: farmer-id })
)

;; Get certification details
(define-read-only (get-certification (farmer-id uint) (cert-type (string-ascii 50)))
  (map-get? certifications { farmer-id: farmer-id, cert-type: cert-type })
)

;; Get farmer ID by owner
(define-read-only (get-farmer-by-owner (owner principal))
  (map-get? farmer-by-owner { owner: owner })
)

;; Emergency pause (admin only)
(define-public (toggle-contract-pause)
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (var-set contract-paused (not (var-get contract-paused)))
    (ok (var-get contract-paused))
  )
)

;; Get contract status
(define-read-only (get-contract-info)
  {
    paused: (var-get contract-paused),
    next-farmer-id: (var-get next-farmer-id),
    owner: CONTRACT-OWNER
  }
)
