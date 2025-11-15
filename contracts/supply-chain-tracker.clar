
;; title: supply-chain-tracker
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

(define-map products
  { product-id: uint }
  { name: (string-ascii 40), producer: principal, origin: (string-ascii 30), timestamp: uint }
)

(define-map shipments
  { shipment-id: uint }
  { product-id: uint, current-holder: principal, verified: bool, location: (string-ascii 40) }
)

(define-map recalls
  { recall-id: uint }
  { product-id: uint, reason: (string-ascii 50), initiated-by: principal, active: bool }
)

(define-map verification-protocols
  { protocol-id: uint }
  { product-id: uint, verifier: principal, verified-at: uint, passed: bool }
)

(define-data-var next-product-id uint u0)
(define-data-var next-shipment-id uint u0)
(define-data-var next-recall-id uint u0)
(define-data-var next-protocol-id uint u0)

;; public functions
;;

(define-public (register-product
  (name (string-ascii 40))
  (origin (string-ascii 30)))
  (let ((product-id (var-get next-product-id)))
    (map-set products
      { product-id: product-id }
      { name: name, producer: tx-sender, origin: origin, timestamp: u0 }
    )
    (var-set next-product-id (+ product-id u1))
    (ok product-id)
  )
)

(define-public (create-shipment
  (product-id uint)
  (location (string-ascii 40)))
  (let ((shipment-id (var-get next-shipment-id)))
    (map-set shipments
      { shipment-id: shipment-id }
      { product-id: product-id, current-holder: tx-sender, verified: false, location: location }
    )
    (var-set next-shipment-id (+ shipment-id u1))
    (ok shipment-id)
  )
)

(define-public (submit-verification
  (product-id uint)
  (passed bool))
  (let ((protocol-id (var-get next-protocol-id)))
    (map-set verification-protocols
      { protocol-id: protocol-id }
      { product-id: product-id, verifier: tx-sender, verified-at: u0, passed: passed }
    )
    (var-set next-protocol-id (+ protocol-id u1))
    (ok protocol-id)
  )
)

(define-public (initiate-recall
  (product-id uint)
  (reason (string-ascii 50)))
  (let ((recall-id (var-get next-recall-id)))
    (map-set recalls
      { recall-id: recall-id }
      { product-id: product-id, reason: reason, initiated-by: tx-sender, active: true }
    )
    (var-set next-recall-id (+ recall-id u1))
    (ok recall-id)
  )
)

(define-public (update-shipment-holder
  (shipment-id uint)
  (new-holder principal))
  (match (map-get? shipments { shipment-id: shipment-id })
    shipment (begin
      (map-set shipments
        { shipment-id: shipment-id }
        (merge shipment { current-holder: new-holder })
      )
      (ok true)
    )
    (err u404)
  )
)

;; read only functions
;;

(define-read-only (get-product (product-id uint))
  (map-get? products { product-id: product-id })
)

(define-read-only (get-shipment (shipment-id uint))
  (map-get? shipments { shipment-id: shipment-id })
)

(define-read-only (get-recall (recall-id uint))
  (map-get? recalls { recall-id: recall-id })
)

(define-read-only (get-verification (protocol-id uint))
  (map-get? verification-protocols { protocol-id: protocol-id })
)

;; private functions

