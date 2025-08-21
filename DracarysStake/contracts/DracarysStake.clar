;; DracarysStake Contract
;; A mystical vault where dragons guard their treasure with magical rewards

;; Constants
(define-constant dragon-master tx-sender)
(define-constant err-dragon-master-only (err u200))
(define-constant err-insufficient-gold (err u201))
(define-constant err-not-active-guardian (err u202))
(define-constant err-no-treasure (err u203))
(define-constant err-invalid-dragon-rank (err u204))
(define-constant err-ancient-scroll-inactive (err u205))
(define-constant err-already-cast-vote (err u206))
(define-constant err-flame-breath-cooling (err u207))

;; Dragon ranks (in STX)
(define-constant wyrmling-threshold u100000000) ;; 100 STX
(define-constant young-dragon-threshold u1000000000) ;; 1,000 STX
(define-constant ancient-dragon-threshold u10000000000) ;; 10,000 STX

;; Treasure multipliers (base points)
(define-constant wyrmling-power u1000) ;; 1x
(define-constant young-dragon-power u1250) ;; 1.25x
(define-constant ancient-dragon-power u1500) ;; 1.5x

;; Magical timelock periods
(define-constant flame-breath-cooldown-cycles u100) ;; Cycles between treasure withdrawal
(define-constant ancient-council-duration u1440) ;; ~10 days in blocks

;; Data Variables
(define-data-var total-hoard uint u0)
(define-data-var lair-active bool true)
(define-data-var treasure-season uint u0)
(define-data-var accumulated-gems uint u0)
(define-data-var ancient-scroll-id uint u0)
(define-data-var mystical-price uint u0)

;; Data Maps
(define-map guardian-hoards principal uint)
(define-map guardian-gems principal uint)
(define-map dragon-ranks principal uint)
(define-map seasonal-treasures uint uint)
(define-map bloodline-bonds {ancestor: principal, descendant: principal} uint)
(define-map last-breath-cycle principal uint)
(define-map ancient-scrolls uint {
    scribe: principal,
    dawn-cycle: uint,
    dusk-cycle: uint,
    inscription: (string-utf8 256),
    active: bool
})

;; Read-only functions
(define-read-only (get-guardian-hoard (guardian principal))
    (default-to u0 (map-get? guardian-hoards guardian))
)

(define-map council-votes {scroll: uint, voter: principal} bool)
(define-map council-tallies uint {aye: uint, nay: uint})

;; Bloodline System
(define-public (forge-bloodline (ancestor principal))
    (let (
        (descendant tx-sender)
        (bloodline-blessing (/ (var-get total-hoard) u100)) ;; 1% bonus
    )
    (map-set bloodline-bonds {ancestor: ancestor, descendant: descendant} bloodline-blessing)
    (ok bloodline-blessing))
)

(define-read-only (get-bloodline-blessing (ancestor principal) (descendant principal))
    (default-to u0 (map-get? bloodline-bonds {ancestor: ancestor, descendant: descendant}))
)

;; Enhanced Hoarding with Dragon Ranks
(define-public (guard-treasure (gold-amount uint))
    (let (
        (current-hoard (get-guardian-hoard tx-sender))
        (new-hoard (+ current-hoard gold-amount))
        (dragon-rank (ascertain-dragon-rank new-hoard))
    )
    (asserts! (>= gold-amount wyrmling-threshold) (err u208))
    (try! (stx-transfer? gold-amount tx-sender (as-contract tx-sender)))
    
    ;; Update guardian's hoard and rank
    (map-set guardian-hoards tx-sender new-hoard)
    (map-set dragon-ranks tx-sender dragon-rank)
    
    ;; Update total hoard amount
    (var-set total-hoard (+ (var-get total-hoard) gold-amount))
    
    (ok gold-amount))
)

;; Ranked treasure withdrawal with flame breath cooldown
(define-public (release-treasure (gold-amount uint))
    (let (
        (current-hoard (get-guardian-hoard tx-sender))
        (last-breath (default-to u0 (map-get? last-breath-cycle tx-sender)))
        (current-cycle stacks-block-height)
    )
    (asserts! (>= current-hoard gold-amount) err-insufficient-gold)
    (asserts! (>= (- current-cycle last-breath) flame-breath-cooldown-cycles) err-flame-breath-cooling)
    
    ;; Transfer STX back to guardian
    (try! (as-contract (stx-transfer? gold-amount (as-contract tx-sender) tx-sender)))
    
    ;; Update guardian's hoard and record flame breath cycle
    (map-set guardian-hoards tx-sender (- current-hoard gold-amount))
    (map-set last-breath-cycle tx-sender current-cycle)
    
    ;; Update total hoard amount
    (var-set total-hoard (- (var-get total-hoard) gold-amount))
    
    (ok gold-amount))
)

;; Helper functions
(define-private (ascertain-dragon-rank (hoard uint))
    (if (>= hoard ancient-dragon-threshold)
        u3
        (if (>= hoard young-dragon-threshold)
            u2
            u1))
)

;; Ancient Council System
(define-public (inscribe-ancient-scroll (inscription (string-utf8 256)))
    (let (
        (scroll-id (var-get ancient-scroll-id))
        (dawn-cycle stacks-block-height)
        (dusk-cycle (+ dawn-cycle ancient-council-duration))
        (guardian-hoard (get-guardian-hoard tx-sender))
    )
    (asserts! (>= guardian-hoard young-dragon-threshold) (err u209))
    
    ;; Create new ancient scroll
    (map-set ancient-scrolls scroll-id {
        scribe: tx-sender,
        dawn-cycle: dawn-cycle,
        dusk-cycle: dusk-cycle,
        inscription: inscription,
        active: true
    })
    
    ;; Initialize council tallies
    (map-set council-tallies scroll-id {aye: u0, nay: u0})
    
    ;; Increment scroll ID
    (var-set ancient-scroll-id (+ scroll-id u1))
    
    (ok scroll-id))
)

(define-public (cast-council-vote (scroll-id uint) (aye-vote bool))
    (let (
        (scroll (unwrap! (map-get? ancient-scrolls scroll-id) err-ancient-scroll-inactive))
        (dragon-influence (get-dragon-influence tx-sender))
        (current-tallies (default-to {aye: u0, nay: u0} (map-get? council-tallies scroll-id)))
    )
    (asserts! (not (default-to false (map-get? council-votes {scroll: scroll-id, voter: tx-sender}))) err-already-cast-vote)
    (asserts! (and (>= stacks-block-height (get dawn-cycle scroll)) (<= stacks-block-height (get dusk-cycle scroll))) err-ancient-scroll-inactive)
    
    ;; Record vote
    (map-set council-votes {scroll: scroll-id, voter: tx-sender} aye-vote)
    
    ;; Update vote tallies
    (if aye-vote
        (map-set council-tallies scroll-id 
            {aye: (+ (get aye current-tallies) dragon-influence), 
             nay: (get nay current-tallies)})
        (map-set council-tallies scroll-id 
            {aye: (get aye current-tallies), 
             nay: (+ (get nay current-tallies) dragon-influence)}))
    
    (ok true))
)

(define-private (get-dragon-influence (guardian principal))
    (let (
        (hoard (get-guardian-hoard guardian))
        (rank (default-to u1 (map-get? dragon-ranks guardian)))
    )
    (/ (* hoard rank) u100)) ;; Dragon influence = hoard * rank / 100
)

;; Mystical Price Oracle
(define-public (divine-price (new-price uint))
    (begin
        (asserts! (is-eq tx-sender dragon-master) err-dragon-master-only)
        (var-set mystical-price new-price)
        (ok new-price))
)

;; Enhanced gem calculation with dragon ranks
(define-public (divine-gem-rewards (guardian principal))
    (let (
        (guardian-hoard (get-guardian-hoard guardian))
        (guardian-rank (default-to u1 (map-get? dragon-ranks guardian)))
        (rank-power (get-dragon-power guardian-rank))
        (total (var-get total-hoard))
        (season-gems (default-to u0 (map-get? seasonal-treasures (- (var-get treasure-season) u1))))
    )
    (if (is-eq total u0)
        (ok u0)
        (ok (/ (* (* guardian-hoard season-gems) rank-power) (* total u1000))))
))

(define-private (get-dragon-power (rank uint))
    (if (is-eq rank u3)
        ancient-dragon-power
        (if (is-eq rank u2)
            young-dragon-power
            wyrmling-power))
)

;; Emergency dragon master functions with timelock
(define-data-var emergency-binding uint u0)
(define-constant binding-delay u144) ;; ~24 hours in blocks

(define-public (initiate-emergency-exodus)
    (begin
        (asserts! (is-eq tx-sender dragon-master) err-dragon-master-only)
        (var-set emergency-binding (+ stacks-block-height binding-delay))
        (ok stacks-block-height))
)

(define-public (execute-emergency-exodus)
    (begin
        (asserts! (is-eq tx-sender dragon-master) err-dragon-master-only)
        (asserts! (>= stacks-block-height (var-get emergency-binding)) (err u210))
        (let (
            (treasure-vault (stx-get-balance (as-contract tx-sender)))
        )
        (try! (as-contract (stx-transfer? treasure-vault (as-contract tx-sender) dragon-master)))
        (ok treasure-vault)))
)