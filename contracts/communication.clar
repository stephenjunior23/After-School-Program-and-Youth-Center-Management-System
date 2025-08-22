;; Communication Contract
;; Manages announcements, progress reports, and parent communication

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u400))
(define-constant ERR-MESSAGE-NOT-FOUND (err u401))
(define-constant ERR-INVALID-INPUT (err u402))

;; Data Variables
(define-data-var next-message-id uint u1)
(define-data-var next-report-id uint u1)

;; Data Maps
(define-map announcements uint {
  title: (string-ascii 100),
  content: (string-ascii 500),
  target-audience: (string-ascii 50),
  created-by: principal,
  created-at: uint,
  priority: (string-ascii 10)
})

(define-map progress-reports uint {
  student-id: uint,
  program-id: uint,
  report-content: (string-ascii 1000),
  behavioral-notes: (string-ascii 500),
  attendance-rate: uint,
  created-by: principal,
  created-at: uint
})

(define-map parent-feedback uint {
  student-id: uint,
  feedback-content: (string-ascii 500),
  rating: uint,
  submitted-by: principal,
  submitted-at: uint,
  response: (string-ascii 500)
})

(define-map meeting-requests uint {
  student-id: uint,
  requested-by: principal,
  purpose: (string-ascii 200),
  preferred-date: uint,
  status: (string-ascii 20),
  created-at: uint
})

;; Read-only functions
(define-read-only (get-announcement (message-id uint))
  (map-get? announcements message-id)
)

(define-read-only (get-progress-report (report-id uint))
  (map-get? progress-reports report-id)
)

(define-read-only (get-parent-feedback (feedback-id uint))
  (map-get? parent-feedback feedback-id)
)

(define-read-only (get-meeting-request (request-id uint))
  (map-get? meeting-requests request-id)
)

(define-read-only (get-next-message-id)
  (var-get next-message-id)
)

(define-read-only (get-next-report-id)
  (var-get next-report-id)
)

;; Public functions
(define-public (create-announcement
  (title (string-ascii 100))
  (content (string-ascii 500))
  (target-audience (string-ascii 50))
  (priority (string-ascii 10))
)
  (let ((message-id (var-get next-message-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len title) u0) ERR-INVALID-INPUT)
    (asserts! (> (len content) u0) ERR-INVALID-INPUT)

    (map-set announcements message-id {
      title: title,
      content: content,
      target-audience: target-audience,
      created-by: tx-sender,
      created-at: block-height,
      priority: priority
    })

    (var-set next-message-id (+ message-id u1))
    (ok message-id)
  )
)

(define-public (create-progress-report
  (student-id uint)
  (program-id uint)
  (report-content (string-ascii 1000))
  (behavioral-notes (string-ascii 500))
  (attendance-rate uint)
)
  (let ((report-id (var-get next-report-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len report-content) u0) ERR-INVALID-INPUT)
    (asserts! (<= attendance-rate u100) ERR-INVALID-INPUT)

    (map-set progress-reports report-id {
      student-id: student-id,
      program-id: program-id,
      report-content: report-content,
      behavioral-notes: behavioral-notes,
      attendance-rate: attendance-rate,
      created-by: tx-sender,
      created-at: block-height
    })

    (var-set next-report-id (+ report-id u1))
    (ok report-id)
  )
)

(define-public (submit-parent-feedback
  (student-id uint)
  (feedback-content (string-ascii 500))
  (rating uint)
)
  (let ((feedback-id (var-get next-message-id)))
    (asserts! (> (len feedback-content) u0) ERR-INVALID-INPUT)
    (asserts! (<= rating u5) ERR-INVALID-INPUT)
    (asserts! (> rating u0) ERR-INVALID-INPUT)

    (map-set parent-feedback feedback-id {
      student-id: student-id,
      feedback-content: feedback-content,
      rating: rating,
      submitted-by: tx-sender,
      submitted-at: block-height,
      response: ""
    })

    (var-set next-message-id (+ feedback-id u1))
    (ok feedback-id)
  )
)

(define-public (respond-to-feedback (feedback-id uint) (response (string-ascii 500)))
  (let ((feedback (unwrap! (map-get? parent-feedback feedback-id) ERR-MESSAGE-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len response) u0) ERR-INVALID-INPUT)

    (map-set parent-feedback feedback-id (merge feedback { response: response }))
    (ok true)
  )
)

(define-public (request-meeting
  (student-id uint)
  (purpose (string-ascii 200))
  (preferred-date uint)
)
  (let ((request-id (var-get next-message-id)))
    (asserts! (> (len purpose) u0) ERR-INVALID-INPUT)
    (asserts! (> preferred-date block-height) ERR-INVALID-INPUT)

    (map-set meeting-requests request-id {
      student-id: student-id,
      requested-by: tx-sender,
      purpose: purpose,
      preferred-date: preferred-date,
      status: "pending",
      created-at: block-height
    })

    (var-set next-message-id (+ request-id u1))
    (ok request-id)
  )
)

(define-public (update-meeting-status (request-id uint) (new-status (string-ascii 20)))
  (let ((request (unwrap! (map-get? meeting-requests request-id) ERR-MESSAGE-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (map-set meeting-requests request-id (merge request { status: new-status }))
    (ok true)
  )
)
