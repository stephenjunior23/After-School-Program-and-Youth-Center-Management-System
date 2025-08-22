;; Community Partnership Contract
;; Manages partnerships, resources, and community engagement

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-PARTNER-NOT-FOUND (err u501))
(define-constant ERR-INVALID-INPUT (err u502))
(define-constant ERR-RESOURCE-NOT-FOUND (err u503))

;; Data Variables
(define-data-var next-partner-id uint u1)
(define-data-var next-resource-id uint u1)

;; Data Maps
(define-map community-partners uint {
  name: (string-ascii 100),
  contact-info: (string-ascii 200),
  partnership-type: (string-ascii 50),
  contribution: (string-ascii 300),
  active: bool,
  partnership-start: uint,
  compliance-score: uint
})

(define-map shared-resources uint {
  name: (string-ascii 100),
  description: (string-ascii 300),
  provider-id: uint,
  resource-type: (string-ascii 50),
  availability: (string-ascii 100),
  cost: uint,
  active: bool
})

(define-map volunteer-hours { partner-id: uint, date: uint } uint)
(define-map resource-usage { resource-id: uint, program-id: uint, date: uint } uint)

;; Read-only functions
(define-read-only (get-partner (partner-id uint))
  (map-get? community-partners partner-id)
)

(define-read-only (get-resource (resource-id uint))
  (map-get? shared-resources resource-id)
)

(define-read-only (get-volunteer-hours (partner-id uint) (date uint))
  (default-to u0 (map-get? volunteer-hours { partner-id: partner-id, date: date }))
)

(define-read-only (get-resource-usage (resource-id uint) (program-id uint) (date uint))
  (default-to u0 (map-get? resource-usage { resource-id: resource-id, program-id: program-id, date: date }))
)

(define-read-only (get-next-partner-id)
  (var-get next-partner-id)
)

(define-read-only (get-next-resource-id)
  (var-get next-resource-id)
)

;; Public functions
(define-public (register-partner
  (name (string-ascii 100))
  (contact-info (string-ascii 200))
  (partnership-type (string-ascii 50))
  (contribution (string-ascii 300))
)
  (let ((partner-id (var-get next-partner-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len contact-info) u0) ERR-INVALID-INPUT)

    (map-set community-partners partner-id {
      name: name,
      contact-info: contact-info,
      partnership-type: partnership-type,
      contribution: contribution,
      active: true,
      partnership-start: block-height,
      compliance-score: u100
    })

    (var-set next-partner-id (+ partner-id u1))
    (ok partner-id)
  )
)

(define-public (add-shared-resource
  (name (string-ascii 100))
  (description (string-ascii 300))
  (provider-id uint)
  (resource-type (string-ascii 50))
  (availability (string-ascii 100))
  (cost uint)
)
  (let ((resource-id (var-get next-resource-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? community-partners provider-id)) ERR-PARTNER-NOT-FOUND)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)

    (map-set shared-resources resource-id {
      name: name,
      description: description,
      provider-id: provider-id,
      resource-type: resource-type,
      availability: availability,
      cost: cost,
      active: true
    })

    (var-set next-resource-id (+ resource-id u1))
    (ok resource-id)
  )
)

(define-public (record-volunteer-hours (partner-id uint) (hours uint))
  (let ((partner (unwrap! (map-get? community-partners partner-id) ERR-PARTNER-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (get active partner) ERR-INVALID-INPUT)
    (asserts! (> hours u0) ERR-INVALID-INPUT)

    (map-set volunteer-hours
      { partner-id: partner-id, date: block-height }
      hours
    )
    (ok true)
  )
)

(define-public (track-resource-usage (resource-id uint) (program-id uint) (usage-amount uint))
  (let ((resource (unwrap! (map-get? shared-resources resource-id) ERR-RESOURCE-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (get active resource) ERR-INVALID-INPUT)
    (asserts! (> usage-amount u0) ERR-INVALID-INPUT)

    (map-set resource-usage
      { resource-id: resource-id, program-id: program-id, date: block-height }
      usage-amount
    )
    (ok true)
  )
)

(define-public (update-compliance-score (partner-id uint) (new-score uint))
  (let ((partner (unwrap! (map-get? community-partners partner-id) ERR-PARTNER-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (<= new-score u100) ERR-INVALID-INPUT)

    (map-set community-partners partner-id (merge partner { compliance-score: new-score }))
    (ok true)
  )
)

(define-public (toggle-partner-status (partner-id uint))
  (let ((partner (unwrap! (map-get? community-partners partner-id) ERR-PARTNER-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (map-set community-partners partner-id (merge partner { active: (not (get active partner)) }))
    (ok true)
  )
)

(define-public (toggle-resource-status (resource-id uint))
  (let ((resource (unwrap! (map-get? shared-resources resource-id) ERR-RESOURCE-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (map-set shared-resources resource-id (merge resource { active: (not (get active resource)) }))
    (ok true)
  )
)
