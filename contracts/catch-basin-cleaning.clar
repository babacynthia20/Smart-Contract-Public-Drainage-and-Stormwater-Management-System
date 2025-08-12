;; Catch Basin Cleaning Contract
;; Schedules regular cleaning of street-level storm water collection points

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-INVALID-INPUT (err u301))
(define-constant ERR-NOT-FOUND (err u302))
(define-constant ERR-ALREADY-SCHEDULED (err u303))
(define-constant ERR-INVALID-STATUS (err u304))

;; Data Variables
(define-data-var next-basin-id uint u1)
(define-data-var next-cleaning-id uint u1)
(define-data-var next-route-id uint u1)

;; Data Maps
(define-map catch-basins
  { basin-id: uint }
  {
    location: (string-ascii 100),
    installation-date: uint,
    basin-type: (string-ascii 30),
    capacity: uint,
    current-debris-level: uint,
    last-cleaned: uint,
    cleaning-frequency: uint,
    priority-level: uint,
    accessibility: (string-ascii 20)
  }
)

(define-map cleaning-schedules
  { cleaning-id: uint }
  {
    basin-id: uint,
    scheduled-date: uint,
    assigned-crew: principal,
    estimated-duration: uint,
    status: (string-ascii 20),
    actual-completion-date: (optional uint),
    debris-removed: (optional uint),
    notes: (optional (string-ascii 200))
  }
)

(define-map cleaning-crews
  { crew: principal }
  {
    crew-name: (string-ascii 100),
    crew-size: uint,
    equipment-type: (string-ascii 50),
    daily-capacity: uint,
    active: bool,
    current-route: (optional uint)
  }
)

(define-map cleaning-routes
  { route-id: uint }
  {
    route-name: (string-ascii 100),
    basin-list: (list 20 uint),
    estimated-time: uint,
    assigned-crew: (optional principal),
    route-status: (string-ascii 20),
    last-completed: uint
  }
)

(define-map debris-reports
  { basin-id: uint, report-date: uint }
  {
    debris-type: (string-ascii 50),
    volume-estimate: uint,
    blockage-severity: uint,
    reported-by: principal,
    requires-immediate-attention: bool
  }
)

;; Authorization Functions
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (is-authorized-crew (crew principal))
  (default-to false (get active (map-get? cleaning-crews { crew: crew })))
)

;; Basin Management Functions
(define-public (register-catch-basin
  (location (string-ascii 100))
  (installation-date uint)
  (basin-type (string-ascii 30))
  (capacity uint)
  (cleaning-frequency uint)
  (priority-level uint)
  (accessibility (string-ascii 20)))
  (let ((basin-id (var-get next-basin-id)))
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (> (len location) u0) ERR-INVALID-INPUT)
    (asserts! (> capacity u0) ERR-INVALID-INPUT)
    (asserts! (> cleaning-frequency u0) ERR-INVALID-INPUT)
    (asserts! (<= priority-level u5) ERR-INVALID-INPUT)
    (asserts! (> priority-level u0) ERR-INVALID-INPUT)

    (map-set catch-basins
      { basin-id: basin-id }
      {
        location: location,
        installation-date: installation-date,
        basin-type: basin-type,
        capacity: capacity,
        current-debris-level: u0,
        last-cleaned: u0,
        cleaning-frequency: cleaning-frequency,
        priority-level: priority-level,
        accessibility: accessibility
      }
    )
    (var-set next-basin-id (+ basin-id u1))
    (ok basin-id)
  )
)

(define-public (schedule-cleaning
  (basin-id uint)
  (scheduled-date uint)
  (assigned-crew principal)
  (estimated-duration uint))
  (let ((cleaning-id (var-get next-cleaning-id))
        (basin (unwrap! (map-get? catch-basins { basin-id: basin-id }) ERR-NOT-FOUND)))
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (is-authorized-crew assigned-crew) ERR-NOT-AUTHORIZED)
    (asserts! (> scheduled-date block-height) ERR-INVALID-INPUT)
    (asserts! (> estimated-duration u0) ERR-INVALID-INPUT)

    (map-set cleaning-schedules
      { cleaning-id: cleaning-id }
      {
        basin-id: basin-id,
        scheduled-date: scheduled-date,
        assigned-crew: assigned-crew,
        estimated-duration: estimated-duration,
        status: "scheduled",
        actual-completion-date: none,
        debris-removed: none,
        notes: none
      }
    )
    (var-set next-cleaning-id (+ cleaning-id u1))
    (ok cleaning-id)
  )
)

(define-public (complete-cleaning
  (cleaning-id uint)
  (completion-date uint)
  (debris-removed uint)
  (notes (string-ascii 200)))
  (let ((cleaning (unwrap! (map-get? cleaning-schedules { cleaning-id: cleaning-id }) ERR-NOT-FOUND)))
    (asserts! (or (is-contract-owner) (is-eq tx-sender (get assigned-crew cleaning))) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status cleaning) "scheduled") ERR-INVALID-STATUS)

    (map-set cleaning-schedules
      { cleaning-id: cleaning-id }
      (merge cleaning {
        status: "completed",
        actual-completion-date: (some completion-date),
        debris-removed: (some debris-removed),
        notes: (some notes)
      })
    )

    ;; Update basin last cleaned date and reset debris level
    (let ((basin-id (get basin-id cleaning)))
      (match (map-get? catch-basins { basin-id: basin-id })
        basin-data (map-set catch-basins
          { basin-id: basin-id }
          (merge basin-data {
            last-cleaned: completion-date,
            current-debris-level: u0
          }))
        false
      )
    )
    (ok true)
  )
)

(define-public (update-debris-level
  (basin-id uint)
  (debris-level uint))
  (let ((basin (unwrap! (map-get? catch-basins { basin-id: basin-id }) ERR-NOT-FOUND)))
    (asserts! (or (is-contract-owner) (is-authorized-crew tx-sender)) ERR-NOT-AUTHORIZED)
    (asserts! (<= debris-level (get capacity basin)) ERR-INVALID-INPUT)

    (map-set catch-basins
      { basin-id: basin-id }
      (merge basin { current-debris-level: debris-level })
    )
    (ok true)
  )
)

(define-public (register-cleaning-crew
  (crew principal)
  (crew-name (string-ascii 100))
  (crew-size uint)
  (equipment-type (string-ascii 50))
  (daily-capacity uint))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (> (len crew-name) u0) ERR-INVALID-INPUT)
    (asserts! (> crew-size u0) ERR-INVALID-INPUT)
    (asserts! (> daily-capacity u0) ERR-INVALID-INPUT)

    (map-set cleaning-crews
      { crew: crew }
      {
        crew-name: crew-name,
        crew-size: crew-size,
        equipment-type: equipment-type,
        daily-capacity: daily-capacity,
        active: true,
        current-route: none
      }
    )
    (ok true)
  )
)

(define-public (create-cleaning-route
  (route-name (string-ascii 100))
  (basin-list (list 20 uint))
  (estimated-time uint))
  (let ((route-id (var-get next-route-id)))
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (> (len route-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len basin-list) u0) ERR-INVALID-INPUT)
    (asserts! (> estimated-time u0) ERR-INVALID-INPUT)

    (map-set cleaning-routes
      { route-id: route-id }
      {
        route-name: route-name,
        basin-list: basin-list,
        estimated-time: estimated-time,
        assigned-crew: none,
        route-status: "available",
        last-completed: u0
      }
    )
    (var-set next-route-id (+ route-id u1))
    (ok route-id)
  )
)

(define-public (assign-route-to-crew
  (route-id uint)
  (crew principal))
  (let ((route (unwrap! (map-get? cleaning-routes { route-id: route-id }) ERR-NOT-FOUND)))
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (is-authorized-crew crew) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get route-status route) "available") ERR-INVALID-STATUS)

    (map-set cleaning-routes
      { route-id: route-id }
      (merge route {
        assigned-crew: (some crew),
        route-status: "assigned"
      })
    )

    ;; Update crew's current route
    (match (map-get? cleaning-crews { crew: crew })
      crew-data (map-set cleaning-crews
        { crew: crew }
        (merge crew-data { current-route: (some route-id) }))
      false
    )
    (ok true)
  )
)

(define-public (report-debris
  (basin-id uint)
  (debris-type (string-ascii 50))
  (volume-estimate uint)
  (blockage-severity uint)
  (requires-immediate-attention bool))
  (begin
    (asserts! (is-some (map-get? catch-basins { basin-id: basin-id })) ERR-NOT-FOUND)
    (asserts! (> (len debris-type) u0) ERR-INVALID-INPUT)
    (asserts! (<= blockage-severity u10) ERR-INVALID-INPUT)
    (asserts! (> blockage-severity u0) ERR-INVALID-INPUT)

    (map-set debris-reports
      { basin-id: basin-id, report-date: block-height }
      {
        debris-type: debris-type,
        volume-estimate: volume-estimate,
        blockage-severity: blockage-severity,
        reported-by: tx-sender,
        requires-immediate-attention: requires-immediate-attention
      }
    )
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-catch-basin (basin-id uint))
  (map-get? catch-basins { basin-id: basin-id })
)

(define-read-only (get-cleaning-schedule (cleaning-id uint))
  (map-get? cleaning-schedules { cleaning-id: cleaning-id })
)

(define-read-only (get-crew-info (crew principal))
  (map-get? cleaning-crews { crew: crew })
)

(define-read-only (get-cleaning-route (route-id uint))
  (map-get? cleaning-routes { route-id: route-id })
)

(define-read-only (get-basins-needing-cleaning (current-date uint))
  ;; This would return basins that need cleaning based on frequency and last cleaned date
  (let ((basin-id u1)) ;; Placeholder - would iterate through all basins
    (match (map-get? catch-basins { basin-id: basin-id })
      basin-data
        (if (>= (- current-date (get last-cleaned basin-data)) (get cleaning-frequency basin-data))
          (some basin-id)
          none)
      none
    )
  )
)

(define-read-only (get-debris-level-percentage (basin-id uint))
  (match (map-get? catch-basins { basin-id: basin-id })
    basin-data
      (let ((capacity (get capacity basin-data))
            (current-level (get current-debris-level basin-data)))
        (if (> capacity u0)
          (some (/ (* current-level u100) capacity))
          none))
    none
  )
)
