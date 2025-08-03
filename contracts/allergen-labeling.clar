;; Allergen Labeling Verification Contract
;; Provides accurate allergen information for consumers with food sensitivities

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u400))
(define-constant ERR-PRODUCT-NOT-FOUND (err u401))
(define-constant ERR-INVALID-INPUT (err u402))
(define-constant ERR-ALLERGEN-EXISTS (err u403))
(define-constant ERR-ALLERGEN-NOT-FOUND (err u404))
(define-constant ERR-LABEL-NOT-VERIFIED (err u405))

;; Common allergens list
(define-constant ALLERGEN-MILK "milk")
(define-constant ALLERGEN-EGGS "eggs")
(define-constant ALLERGEN-FISH "fish")
(define-constant ALLERGEN-SHELLFISH "shellfish")
(define-constant ALLERGEN-TREE-NUTS "tree-nuts")
(define-constant ALLERGEN-PEANUTS "peanuts")
(define-constant ALLERGEN-WHEAT "wheat")
(define-constant ALLERGEN-SOYBEANS "soybeans")
(define-constant ALLERGEN-SESAME "sesame")

;; Data Variables
(define-data-var next-label-id uint u1)
(define-data-var contract-paused bool false)

;; Data Maps
(define-map product-labels
  { label-id: uint }
  {
    batch-id: uint,
    product-name: (string-ascii 100),
    ingredients: (string-ascii 500),
    created-by: principal,
    creation-block: uint,
    verified: bool,
    verified-by: (optional principal),
    verification-block: uint,
    active: bool
  }
)

(define-map product-allergens
  { label-id: uint, allergen: (string-ascii 20) }
  {
    present: bool,
    cross-contamination-risk: bool,
    notes: (string-ascii 200),
    added-by: principal,
    added-block: uint
  }
)

(define-map batch-labels
  { batch-id: uint }
  { label-id: uint }
)

(define-map allergen-warnings
  { label-id: uint }
  {
    warning-text: (string-ascii 300),
    severity: (string-ascii 20),
    created-by: principal,
    creation-block: uint
  }
)

;; Authorization check
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

;; Validate allergen name
(define-private (is-valid-allergen (allergen (string-ascii 20)))
  (or (is-eq allergen ALLERGEN-MILK)
      (is-eq allergen ALLERGEN-EGGS)
      (is-eq allergen ALLERGEN-FISH)
      (is-eq allergen ALLERGEN-SHELLFISH)
      (is-eq allergen ALLERGEN-TREE-NUTS)
      (is-eq allergen ALLERGEN-PEANUTS)
      (is-eq allergen ALLERGEN-WHEAT)
      (is-eq allergen ALLERGEN-SOYBEANS)
      (is-eq allergen ALLERGEN-SESAME))
)

;; Create allergen label for product batch
(define-public (create-allergen-label
  (batch-id uint)
  (product-name (string-ascii 100))
  (ingredients (string-ascii 500)))
  (let
    (
      (label-id (var-get next-label-id))
      (current-block block-height)
    )
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (> (len product-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len ingredients) u0) ERR-INVALID-INPUT)
    (asserts! (is-none (map-get? batch-labels { batch-id: batch-id })) ERR-ALLERGEN-EXISTS)

    (map-set product-labels
      { label-id: label-id }
      {
        batch-id: batch-id,
        product-name: product-name,
        ingredients: ingredients,
        created-by: tx-sender,
        creation-block: current-block,
        verified: false,
        verified-by: none,
        verification-block: u0,
        active: true
      }
    )

    (map-set batch-labels
      { batch-id: batch-id }
      { label-id: label-id }
    )

    (var-set next-label-id (+ label-id u1))
    (ok label-id)
  )
)

;; Add allergen information to label
(define-public (add-allergen-info
  (label-id uint)
  (allergen (string-ascii 20))
  (present bool)
  (cross-contamination-risk bool)
  (notes (string-ascii 200)))
  (let
    (
      (label (unwrap! (map-get? product-labels { label-id: label-id }) ERR-PRODUCT-NOT-FOUND))
      (current-block block-height)
    )
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (or (is-contract-owner) (is-eq tx-sender (get created-by label))) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-allergen allergen) ERR-INVALID-INPUT)
    (asserts! (get active label) ERR-PRODUCT-NOT-FOUND)

    (map-set product-allergens
      { label-id: label-id, allergen: allergen }
      {
        present: present,
        cross-contamination-risk: cross-contamination-risk,
        notes: notes,
        added-by: tx-sender,
        added-block: current-block
      }
    )
    (ok true)
  )
)

;; Add allergen warning
(define-public (add-allergen-warning
  (label-id uint)
  (warning-text (string-ascii 300))
  (severity (string-ascii 20)))
  (let
    (
      (label (unwrap! (map-get? product-labels { label-id: label-id }) ERR-PRODUCT-NOT-FOUND))
      (current-block block-height)
    )
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (or (is-contract-owner) (is-eq tx-sender (get created-by label))) ERR-NOT-AUTHORIZED)
    (asserts! (> (len warning-text) u0) ERR-INVALID-INPUT)
    (asserts! (or (is-eq severity "low") (is-eq severity "medium") (is-eq severity "high")) ERR-INVALID-INPUT)
    (asserts! (get active label) ERR-PRODUCT-NOT-FOUND)

    (map-set allergen-warnings
      { label-id: label-id }
      {
        warning-text: warning-text,
        severity: severity,
        created-by: tx-sender,
        creation-block: current-block
      }
    )
    (ok true)
  )
)

;; Verify allergen label (admin only)
(define-public (verify-allergen-label (label-id uint))
  (let
    (
      (label (unwrap! (map-get? product-labels { label-id: label-id }) ERR-PRODUCT-NOT-FOUND))
      (current-block block-height)
    )
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (get active label) ERR-PRODUCT-NOT-FOUND)

    (map-set product-labels
      { label-id: label-id }
      (merge label {
        verified: true,
        verified-by: (some tx-sender),
        verification-block: current-block
      })
    )
    (ok true)
  )
)

;; Get allergen label information
(define-read-only (get-allergen-label (label-id uint))
  (map-get? product-labels { label-id: label-id })
)

;; Get allergen information for specific allergen
(define-read-only (get-allergen-info (label-id uint) (allergen (string-ascii 20)))
  (map-get? product-allergens { label-id: label-id, allergen: allergen })
)

;; Get allergen warning
(define-read-only (get-allergen-warning (label-id uint))
  (map-get? allergen-warnings { label-id: label-id })
)

;; Get label ID for batch
(define-read-only (get-batch-label (batch-id uint))
  (map-get? batch-labels { batch-id: batch-id })
)

;; Check if product contains specific allergen
(define-read-only (contains-allergen (label-id uint) (allergen (string-ascii 20)))
  (match (map-get? product-allergens { label-id: label-id, allergen: allergen })
    allergen-info (get present allergen-info)
    false
  )
)

;; Check for cross-contamination risk
(define-read-only (has-cross-contamination-risk (label-id uint) (allergen (string-ascii 20)))
  (match (map-get? product-allergens { label-id: label-id, allergen: allergen })
    allergen-info (get cross-contamination-risk allergen-info)
    false
  )
)

;; Get complete allergen profile for product
(define-read-only (get-allergen-profile (label-id uint))
  (let
    (
      (label (map-get? product-labels { label-id: label-id }))
      (warning (map-get? allergen-warnings { label-id: label-id }))
    )
    {
      label: label,
      warning: warning,
      milk: (map-get? product-allergens { label-id: label-id, allergen: ALLERGEN-MILK }),
      eggs: (map-get? product-allergens { label-id: label-id, allergen: ALLERGEN-EGGS }),
      fish: (map-get? product-allergens { label-id: label-id, allergen: ALLERGEN-FISH }),
      shellfish: (map-get? product-allergens { label-id: label-id, allergen: ALLERGEN-SHELLFISH }),
      tree-nuts: (map-get? product-allergens { label-id: label-id, allergen: ALLERGEN-TREE-NUTS }),
      peanuts: (map-get? product-allergens { label-id: label-id, allergen: ALLERGEN-PEANUTS }),
      wheat: (map-get? product-allergens { label-id: label-id, allergen: ALLERGEN-WHEAT }),
      soybeans: (map-get? product-allergens { label-id: label-id, allergen: ALLERGEN-SOYBEANS }),
      sesame: (map-get? product-allergens { label-id: label-id, allergen: ALLERGEN-SESAME })
    }
  )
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
    next-label-id: (var-get next-label-id),
    owner: CONTRACT-OWNER
  }
)
