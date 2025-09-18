;; VaultF - Music Royalties Distribution Smart Contract
;; A music streaming royalties distribution system for artists and collaborators

;; Error constants
(define-constant ERR-UNAUTHORIZED-LABEL (err u500))
(define-constant ERR-INVALID-ROYALTY-AMOUNT (err u501))
(define-constant ERR-INVALID-ARTIST-POSITION (err u502))
(define-constant ERR-ARTIST-ROSTER-FULL (err u503))
(define-constant ERR-INSUFFICIENT-ROYALTY-FUNDS (err u504))
(define-constant ERR-INVALID-ROYALTY-SHARE (err u505))

;; Record Label Administrator
(define-constant RECORD-LABEL tx-sender)

;; Maximum number of artists in the royalty distribution system
(define-constant MAX-ARTIST-ROSTER u10)

;; Data structures
(define-map artist-roster
  { artist-position: uint }
  {
    musician: principal,
    royalty-share: uint,    ;; Royalty share in basis points (1% = 100)
    earnings-cap: uint,     ;; Maximum earnings per royalty cycle
    total-royalties: uint,
    receiving-royalties: bool
  }
)

;; Track total active artists
(define-data-var active-artists uint u0)

;; Track total streaming royalties collected
(define-data-var total-streaming-royalties uint u0)

;; Track pending royalty payments for distribution
(define-data-var pending-royalty-payments uint u0)

;; Royalty distribution cycles tracking
(define-data-var last-royalty-cycle uint u0)

;; Private functions

;; Validate royalty share percentage (must be between 1 and 10000 basis points)
(define-private (is-valid-royalty-share (share uint))
  (and (> share u0) (<= share u10000))
)

;; Get artist roster information
(define-read-only (get-artist-position (artist-position uint))
  (map-get? artist-roster { artist-position: artist-position })
)

;; Calculate royalty payments for an artist
(define-private (calculate-artist-royalties (artist-position uint) (total-royalty-pool uint))
  (match (map-get? artist-roster { artist-position: artist-position })
    artist-data
    (let
      (
        (share-percentage (get royalty-share artist-data))
        (earnings-cap (get earnings-cap artist-data))
        (calculated-royalties (/ (* total-royalty-pool share-percentage) u10000))
      )
      (if (> calculated-royalties earnings-cap)
        earnings-cap
        calculated-royalties
      )
    )
    u0
  )
)

;; Pay royalties to a single artist
(define-private (pay-artist-royalties (artist-position uint) (total-royalty-pool uint))
  (match (map-get? artist-roster { artist-position: artist-position })
    artist-data
    (let
      (
        (musician (get musician artist-data))
        (current-royalties (get total-royalties artist-data))
        (royalty-payment (calculate-artist-royalties artist-position total-royalty-pool))
      )
      (if (and (get receiving-royalties artist-data) (> royalty-payment u0))
        (begin
          ;; Update artist royalties total
          (map-set artist-roster
            { artist-position: artist-position }
            (merge artist-data { total-royalties: (+ current-royalties royalty-payment) })
          )
          ;; Transfer STX to musician
          (match (as-contract (stx-transfer? royalty-payment tx-sender musician))
            success (ok royalty-payment)
            error (err error)
          )
        )
        (ok u0)
      )
    )
    (ok u0)
  )
)

;; Process all artists for royalty distribution
(define-private (process-all-royalty-payments (total-royalty-pool uint))
  (let
    (
      (artist-count (var-get active-artists))
    )
    (begin
      ;; Process each artist sequentially
      (if (> artist-count u0) (try! (pay-artist-royalties u1 total-royalty-pool)) u0)
      (if (> artist-count u1) (try! (pay-artist-royalties u2 total-royalty-pool)) u0)
      (if (> artist-count u2) (try! (pay-artist-royalties u3 total-royalty-pool)) u0)
      (if (> artist-count u3) (try! (pay-artist-royalties u4 total-royalty-pool)) u0)
      (if (> artist-count u4) (try! (pay-artist-royalties u5 total-royalty-pool)) u0)
      (if (> artist-count u5) (try! (pay-artist-royalties u6 total-royalty-pool)) u0)
      (if (> artist-count u6) (try! (pay-artist-royalties u7 total-royalty-pool)) u0)
      (if (> artist-count u7) (try! (pay-artist-royalties u8 total-royalty-pool)) u0)
      (if (> artist-count u8) (try! (pay-artist-royalties u9 total-royalty-pool)) u0)
      (if (> artist-count u9) (try! (pay-artist-royalties u10 total-royalty-pool)) u0)
      (ok true)
    )
  )
)

;; Public functions

;; Sign a new artist to the royalty distribution system
(define-public (sign-artist-to-label (musician principal) (royalty-share uint) (earnings-cap uint))
  (let
    (
      (current-artists (var-get active-artists))
      (new-artist-position (+ current-artists u1))
    )
    (asserts! (is-eq tx-sender RECORD-LABEL) ERR-UNAUTHORIZED-LABEL)
    (asserts! (< current-artists MAX-ARTIST-ROSTER) ERR-ARTIST-ROSTER-FULL)
    (asserts! (is-valid-royalty-share royalty-share) ERR-INVALID-ROYALTY-SHARE)
    (asserts! (> earnings-cap u0) ERR-INVALID-ROYALTY-AMOUNT)
    
    ;; Add the artist to roster
    (map-set artist-roster
      { artist-position: new-artist-position }
      {
        musician: musician,
        royalty-share: royalty-share,
        earnings-cap: earnings-cap,
        total-royalties: u0,
        receiving-royalties: true
      }
    )
    
    ;; Update active artists count
    (var-set active-artists new-artist-position)
    (ok new-artist-position)
  )
)

;; Toggle artist royalty receiving status (active/inactive)
(define-public (toggle-artist-royalty-status (artist-position uint) (receiving-royalties bool))
  (match (map-get? artist-roster { artist-position: artist-position })
    artist-data
    (begin
      (asserts! (is-eq tx-sender RECORD-LABEL) ERR-UNAUTHORIZED-LABEL)
      (map-set artist-roster
        { artist-position: artist-position }
        (merge artist-data { receiving-royalties: receiving-royalties })
      )
      (ok true)
    )
    ERR-INVALID-ARTIST-POSITION
  )
)

;; Collect streaming royalties (anyone can contribute - streaming platforms, etc.)
(define-public (collect-streaming-royalties (amount uint))
  (begin
    (asserts! (> amount u0) ERR-INVALID-ROYALTY-AMOUNT)
    
    ;; Transfer STX to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    ;; Update royalty totals
    (var-set total-streaming-royalties (+ (var-get total-streaming-royalties) amount))
    (var-set pending-royalty-payments (+ (var-get pending-royalty-payments) amount))
    
    (ok amount)
  )
)

;; Execute royalty distribution to all active artists
(define-public (execute-royalty-distribution)
  (let
    (
      (royalty-pool (var-get pending-royalty-payments))
      (cycle-id (+ (var-get last-royalty-cycle) u1))
    )
    (asserts! (> royalty-pool u0) ERR-INSUFFICIENT-ROYALTY-FUNDS)
    
    ;; Distribute royalties through all active artists
    (try! (process-all-royalty-payments royalty-pool))
    
    ;; Update royalty cycle tracking
    (var-set last-royalty-cycle cycle-id)
    (var-set pending-royalty-payments u0)
    
    (ok cycle-id)
  )
)

;; Label emergency fund withdrawal (record label only)
(define-public (emergency-label-withdrawal (amount uint))
  (begin
    (asserts! (is-eq tx-sender RECORD-LABEL) ERR-UNAUTHORIZED-LABEL)
    (asserts! (<= amount (var-get pending-royalty-payments)) ERR-INSUFFICIENT-ROYALTY-FUNDS)
    
    ;; Transfer STX to record label
    (try! (as-contract (stx-transfer? amount tx-sender RECORD-LABEL)))
    
    ;; Update pending royalty payments
    (var-set pending-royalty-payments (- (var-get pending-royalty-payments) amount))
    
    (ok amount)
  )
)