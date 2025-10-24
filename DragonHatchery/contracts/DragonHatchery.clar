;; Dragon Hatchery Tournament - Mystical Dragon Breeding Competition
;; A decentralized dragon breeding tournament on Stacks blockchain

;; Contract constants
(define-constant GRAND-DRAGONKEEPER tx-sender)
(define-constant HATCHERY-REGISTRATION-FEE u1000000) ;; 1 STX in micro-STX
(define-constant MIN-DRAGON-KEEPERS u2)
(define-constant MAX-DRAGON-KEEPERS u100)
(define-constant ARCANE-TITHE-RATE u5) ;; 5% arcane tithe

;; Error constants
(define-constant ERR-NOT-DRAGONKEEPER (err u100))
(define-constant ERR-ALREADY-REGISTERED (err u101))
(define-constant ERR-HATCHERY-OVERCROWDED (err u102))
(define-constant ERR-INSUFFICIENT-ESSENCE (err u103))
(define-constant ERR-NOT-ENOUGH-KEEPERS (err u104))
(define-constant ERR-TOURNAMENT-INACTIVE (err u105))
(define-constant ERR-ESSENCE-TRANSFER-FAILED (err u106))

;; Data variables
(define-data-var breeding-season uint u0)
(define-data-var hatchery-active bool false)
(define-data-var essence-pool uint u0)
(define-data-var keeper-tally uint u0)
(define-data-var supreme-breeder principal 'SP000000000000000000002Q6VF78)

;; Data maps
(define-map tournament-participants uint (list 100 principal))
(define-map keeper-enrollment {season: uint, breeder: principal} bool)
(define-map breeding-chronicles uint {supreme-breeder: principal, essence-reward: uint, participants: uint, victory-timestamp: uint})

;; Read-only functions
(define-read-only (get-hatchery-details)
  {
    breeding-season: (var-get breeding-season),
    hatchery-active: (var-get hatchery-active),
    essence-pool: (var-get essence-pool),
    keeper-tally: (var-get keeper-tally),
    registration-fee: HATCHERY-REGISTRATION-FEE,
    max-keepers: MAX-DRAGON-KEEPERS
  }
)

(define-read-only (get-active-participants)
  (default-to (list) (map-get? tournament-participants (var-get breeding-season)))
)

(define-read-only (is-keeper-enrolled (breeder principal))
  (default-to false (map-get? keeper-enrollment {season: (var-get breeding-season), breeder: breeder}))
)

(define-read-only (get-breeding-chronicle (season uint))
  (map-get? breeding-chronicles season)
)

(define-read-only (get-registration-cost)
  HATCHERY-REGISTRATION-FEE
)

;; Private functions
(define-private (register-keeper (breeder principal))
  (let ((active-participants (default-to (list) (map-get? tournament-participants (var-get breeding-season)))))
    (begin
      (map-set tournament-participants (var-get breeding-season) (unwrap! (as-max-len? (append active-participants breeder) u100) (err u999)))
      (ok true)
    )
  )
)

(define-private (select-supreme-breeder)
  (let (
    (participants (default-to (list) (map-get? tournament-participants (var-get breeding-season))))
    (total-keepers (var-get keeper-tally))
    (hatching-moment (default-to u0 (get-block-info? time (- block-height u1))))
    (dragon-roar block-height)
    (destiny-calculation (+ hatching-moment dragon-roar (var-get essence-pool)))
    (champion-position (mod destiny-calculation total-keepers))
  )
    (unwrap-panic (element-at participants champion-position))
  )
)

;; Public functions
(define-public (commence-breeding-season)
  (begin
    (asserts! (is-eq tx-sender GRAND-DRAGONKEEPER) ERR-NOT-DRAGONKEEPER)
    (asserts! (not (var-get hatchery-active)) ERR-TOURNAMENT-INACTIVE)
    (var-set breeding-season (+ (var-get breeding-season) u1))
    (var-set hatchery-active true)
    (var-set essence-pool u0)
    (var-set keeper-tally u0)
    (map-set tournament-participants (var-get breeding-season) (list))
    (ok true)
  )
)

(define-public (join-hatchery-tournament)
  (let (
    (active-season (var-get breeding-season))
    (current-keepers (var-get keeper-tally))
  )
    (asserts! (var-get hatchery-active) ERR-TOURNAMENT-INACTIVE)
    (asserts! (< current-keepers MAX-DRAGON-KEEPERS) ERR-HATCHERY-OVERCROWDED)
    (asserts! (not (is-keeper-enrolled tx-sender)) ERR-ALREADY-REGISTERED)
    
    ;; Transfer registration fee from keeper
    (try! (stx-transfer? HATCHERY-REGISTRATION-FEE tx-sender (as-contract tx-sender)))
    
    ;; Add keeper to tournament
    (try! (register-keeper tx-sender))
    (map-set keeper-enrollment {season: active-season, breeder: tx-sender} true)
    (var-set keeper-tally (+ current-keepers u1))
    (var-set essence-pool (+ (var-get essence-pool) HATCHERY-REGISTRATION-FEE))
    
    ;; Check if tournament should conclude
    (if (is-eq (+ current-keepers u1) MAX-DRAGON-KEEPERS)
      (begin
        (try! (announce-supreme-breeder))
        (ok true)
      )
      (ok true)
    )
  )
)

(define-public (announce-supreme-breeder)
  (let (
    (current-keepers (var-get keeper-tally))
    (total-essence (var-get essence-pool))
    (arcane-tithe (/ (* total-essence ARCANE-TITHE-RATE) u100))
    (champion-bounty (- total-essence arcane-tithe))
    (victorious-keeper (select-supreme-breeder))
  )
    (asserts! (var-get hatchery-active) ERR-TOURNAMENT-INACTIVE)
    (asserts! (>= current-keepers MIN-DRAGON-KEEPERS) ERR-NOT-ENOUGH-KEEPERS)
    
    ;; Proclaim the supreme breeder
    (var-set supreme-breeder victorious-keeper)
    
    ;; Transfer bounty to champion
    (try! (as-contract (stx-transfer? champion-bounty tx-sender victorious-keeper)))
    
    ;; Transfer arcane tithe to grand dragonkeeper
    (try! (as-contract (stx-transfer? arcane-tithe tx-sender GRAND-DRAGONKEEPER)))
    
    ;; Record in breeding chronicles
    (map-set breeding-chronicles (var-get breeding-season) {
      supreme-breeder: victorious-keeper,
      essence-reward: champion-bounty,
      participants: current-keepers,
      victory-timestamp: (unwrap-panic (get-block-info? time block-height))
    })
    
    ;; Reset hatchery state
    (var-set hatchery-active false)
    (var-set essence-pool u0)
    (var-set keeper-tally u0)
    
    (ok victorious-keeper)
  )
)

(define-public (dragonkeeper-force-conclusion)
  (begin
    (asserts! (is-eq tx-sender GRAND-DRAGONKEEPER) ERR-NOT-DRAGONKEEPER)
    (announce-supreme-breeder)
  )
)

;; Emergency functions
(define-public (seal-hatchery)
  (begin
    (asserts! (is-eq tx-sender GRAND-DRAGONKEEPER) ERR-NOT-DRAGONKEEPER)
    (var-set hatchery-active false)
    (ok true)
  )
)

(define-public (emergency-essence-withdrawal)
  (let ((hatchery-vault (stx-get-balance (as-contract tx-sender))))
    (asserts! (is-eq tx-sender GRAND-DRAGONKEEPER) ERR-NOT-DRAGONKEEPER)
    (asserts! (not (var-get hatchery-active)) ERR-TOURNAMENT-INACTIVE)
    (try! (as-contract (stx-transfer? hatchery-vault tx-sender GRAND-DRAGONKEEPER)))
    (ok hatchery-vault)
  )
)

;; Initialize contract
(var-set hatchery-active false)