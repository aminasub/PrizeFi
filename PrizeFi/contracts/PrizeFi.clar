;; PrizeFi Smart Contract
;; A prize-linked savings protocol where users deposit STX and earn chances to win prizes

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-insufficient-balance (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-pool-not-active (err u103))
(define-constant err-no-winner-selected (err u104))
(define-constant err-already-claimed (err u105))
(define-constant err-invalid-pool (err u106))
(define-constant err-not-winner (err u107))

;; Minimum deposit amount (1 STX)
(define-constant min-deposit u1000000)

;; Data Variables
(define-data-var total-deposits uint u0)
(define-data-var total-prizes-distributed uint u0)
(define-data-var pool-active bool true)
(define-data-var current-round uint u0)
(define-data-var prize-pool uint u0)

;; Data Maps
(define-map user-deposits principal uint)
(define-map user-tickets principal uint)
(define-map round-winners uint principal)
(define-map prize-amounts uint uint)
(define-map claimed-prizes {user: principal, round: uint} bool)

;; Read-only functions
(define-read-only (get-user-deposit (user principal))
    (default-to u0 (map-get? user-deposits user))
)

(define-read-only (get-user-tickets (user principal))
    (default-to u0 (map-get? user-tickets user))
)

(define-read-only (get-total-deposits)
    (var-get total-deposits)
)

(define-read-only (get-prize-pool)
    (var-get prize-pool)
)

(define-read-only (get-current-round)
    (var-get current-round)
)

(define-read-only (get-round-winner (round uint))
    (map-get? round-winners round)
)

(define-read-only (get-prize-amount (round uint))
    (default-to u0 (map-get? prize-amounts round))
)

(define-read-only (is-pool-active)
    (var-get pool-active)
)

(define-read-only (has-claimed-prize (user principal) (round uint))
    (default-to false (map-get? claimed-prizes {user: user, round: round}))
)

(define-read-only (get-contract-balance)
    (stx-get-balance (as-contract tx-sender))
)

;; Public functions

;; Deposit STX and receive tickets
(define-public (deposit (amount uint))
    (let
        (
            (current-deposit (get-user-deposit tx-sender))
            (tickets (/ amount min-deposit))
            (current-tickets (get-user-tickets tx-sender))
        )
        (asserts! (var-get pool-active) err-pool-not-active)
        (asserts! (>= amount min-deposit) err-invalid-amount)
        
        ;; Transfer STX to contract
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        
        ;; Update user deposit
        (map-set user-deposits tx-sender (+ current-deposit amount))
        
        ;; Update user tickets (1 ticket per 1 STX)
        (map-set user-tickets tx-sender (+ current-tickets tickets))
        
        ;; Update total deposits
        (var-set total-deposits (+ (var-get total-deposits) amount))
        
        ;; Add to prize pool (10% of deposit goes to prize pool)
        (var-set prize-pool (+ (var-get prize-pool) (/ amount u10)))
        
        (ok true)
    )
)

;; Withdraw deposited STX
(define-public (withdraw (amount uint))
    (let
        (
            (current-deposit (get-user-deposit tx-sender))
            (tickets-to-remove (/ amount min-deposit))
            (current-tickets (get-user-tickets tx-sender))
        )
        (asserts! (>= current-deposit amount) err-insufficient-balance)
        (asserts! (>= amount min-deposit) err-invalid-amount)
        
        ;; Update user deposit
        (map-set user-deposits tx-sender (- current-deposit amount))
        
        ;; Update user tickets
        (map-set user-tickets tx-sender (- current-tickets tickets-to-remove))
        
        ;; Update total deposits
        (var-set total-deposits (- (var-get total-deposits) amount))
        
        ;; Transfer STX back to user
        (as-contract (stx-transfer? amount tx-sender tx-sender))
    )
)

;; Draw winner (owner only)
(define-public (draw-winner (winner principal))
    (let
        (
            (round (var-get current-round))
            (prize (var-get prize-pool))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> (get-user-tickets winner) u0) err-invalid-pool)
        (asserts! (> prize u0) err-invalid-amount)
        
        ;; Record winner and prize
        (map-set round-winners round winner)
        (map-set prize-amounts round prize)
        
        ;; Increment round
        (var-set current-round (+ round u1))
        
        ;; Reset prize pool
        (var-set prize-pool u0)
        
        (ok round)
    )
)

;; Claim prize (winner only)
(define-public (claim-prize (round uint))
    (let
        (
            (winner (unwrap! (get-round-winner round) err-no-winner-selected))
            (prize (get-prize-amount round))
        )
        (asserts! (is-eq tx-sender winner) err-not-winner)
        (asserts! (not (has-claimed-prize tx-sender round)) err-already-claimed)
        (asserts! (> prize u0) err-invalid-amount)
        
        ;; Mark as claimed
        (map-set claimed-prizes {user: tx-sender, round: round} true)
        
        ;; Update total prizes distributed
        (var-set total-prizes-distributed (+ (var-get total-prizes-distributed) prize))
        
        ;; Transfer prize to winner
        (as-contract (stx-transfer? prize tx-sender tx-sender))
    )
)

;; Admin functions

;; Toggle pool active status
(define-public (toggle-pool-status)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set pool-active (not (var-get pool-active)))
        (ok true)
    )
)

;; Add funds to prize pool (owner only)
(define-public (fund-prize-pool (amount uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> amount u0) err-invalid-amount)
        
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (var-set prize-pool (+ (var-get prize-pool) amount))
        
        (ok true)
    )
)