;; title: FamilyLegacy
;; version: 1.0.0
;; summary: Multi-generational gaming system for families
;; description: Family members' achievements combine to unlock heritage rewards,
;; encouraging gaming as a shared family activity with persistent benefits

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-not-family-member (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-reward-not-unlocked (err u105))
(define-constant err-reward-already-claimed (err u106))
(define-constant err-insufficient-score (err u107))

;; data vars
(define-data-var next-family-id uint u1)
(define-data-var next-reward-id uint u1)

;; data maps

;; Family registry - tracks all families
(define-map families
    { family-id: uint }
    {
        family-name: (string-ascii 50),
        founder: principal,
        total-score: uint,
        generation-count: uint,
        created-at: uint
    }
)

;; Family members - tracks individual members and their family association
(define-map family-members
    { member: principal }
    {
        family-id: uint,
        member-name: (string-ascii 50),
        personal-score: uint,
        generation: uint,
        joined-at: uint
    }
)

;; Member achievements - tracks individual achievement records
(define-map member-achievements
    { member: principal, achievement-id: uint }
    {
        description: (string-ascii 100),
        score-value: uint,
        achieved-at: uint
    }
)

;; Achievement counter per member
(define-map member-achievement-count
    { member: principal }
    { count: uint }
)

;; Heritage rewards - unlockable rewards based on family scores
(define-map heritage-rewards
    { reward-id: uint }
    {
        reward-name: (string-ascii 50),
        description: (string-ascii 200),
        required-score: uint,
        required-generations: uint,
        bonus-multiplier: uint,
        is-active: bool
    }
)

;; Family reward claims - tracks which families have claimed which rewards
(define-map family-reward-claims
    { family-id: uint, reward-id: uint }
    {
        claimed: bool,
        claimed-at: uint,
        claimed-by: principal
    }
)

;; public functions

;; Create a new family
(define-public (create-family (family-name (string-ascii 50)))
    (let
        (
            (family-id (var-get next-family-id))
            (caller tx-sender)
        )
        ;; Check if caller is already in a family
        (asserts! (is-none (map-get? family-members { member: caller })) err-already-exists)

        ;; Create the family
        (map-set families
            { family-id: family-id }
            {
                family-name: family-name,
                founder: caller,
                total-score: u0,
                generation-count: u1,
                created-at: stacks-block-height
            }
        )

        ;; Add founder as first member (generation 1)
        (map-set family-members
            { member: caller }
            {
                family-id: family-id,
                member-name: family-name,
                personal-score: u0,
                generation: u1,
                joined-at: stacks-block-height
            }
        )

        ;; Initialize achievement count
        (map-set member-achievement-count
            { member: caller }
            { count: u0 }
        )

        ;; Increment next family ID
        (var-set next-family-id (+ family-id u1))

        (ok family-id)
    )
)

;; Join an existing family
(define-public (join-family (family-id uint) (member-name (string-ascii 50)) (generation uint))
    (let
        (
            (caller tx-sender)
            (family-data (unwrap! (map-get? families { family-id: family-id }) err-not-found))
        )
        ;; Check if caller is already in a family
        (asserts! (is-none (map-get? family-members { member: caller })) err-already-exists)

        ;; Check if generation is valid (must be greater than 0)
        (asserts! (> generation u0) err-invalid-amount)

        ;; Add member to family
        (map-set family-members
            { member: caller }
            {
                family-id: family-id,
                member-name: member-name,
                personal-score: u0,
                generation: generation,
                joined-at: stacks-block-height
            }
        )

        ;; Initialize achievement count
        (map-set member-achievement-count
            { member: caller }
            { count: u0 }
        )

        ;; Update generation count if necessary
        (if (> generation (get generation-count family-data))
            (map-set families
                { family-id: family-id }
                (merge family-data { generation-count: generation })
            )
            true
        )

        (ok true)
    )
)

;; Record an achievement for a family member
(define-public (record-achievement (description (string-ascii 100)) (score-value uint))
    (let
        (
            (caller tx-sender)
            (member-data (unwrap! (map-get? family-members { member: caller }) err-not-family-member))
            (family-id (get family-id member-data))
            (family-data (unwrap! (map-get? families { family-id: family-id }) err-not-found))
            (achievement-count-data (unwrap! (map-get? member-achievement-count { member: caller }) err-not-found))
            (achievement-id (get count achievement-count-data))
        )
        ;; Validate score value
        (asserts! (> score-value u0) err-invalid-amount)

        ;; Record the achievement
        (map-set member-achievements
            { member: caller, achievement-id: achievement-id }
            {
                description: description,
                score-value: score-value,
                achieved-at: stacks-block-height
            }
        )

        ;; Update achievement count
        (map-set member-achievement-count
            { member: caller }
            { count: (+ achievement-id u1) }
        )

        ;; Update member's personal score
        (map-set family-members
            { member: caller }
            (merge member-data { personal-score: (+ (get personal-score member-data) score-value) })
        )

        ;; Update family's total score
        (map-set families
            { family-id: family-id }
            (merge family-data { total-score: (+ (get total-score family-data) score-value) })
        )

        (ok achievement-id)
    )
)

;; Create a heritage reward (owner only)
(define-public (create-heritage-reward
    (reward-name (string-ascii 50))
    (description (string-ascii 200))
    (required-score uint)
    (required-generations uint)
    (bonus-multiplier uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> required-score u0) err-invalid-amount)
        (asserts! (> required-generations u0) err-invalid-amount)

        (let
            (
                (reward-id (var-get next-reward-id))
            )
            (map-set heritage-rewards
                { reward-id: reward-id }
                {
                    reward-name: reward-name,
                    description: description,
                    required-score: required-score,
                    required-generations: required-generations,
                    bonus-multiplier: bonus-multiplier,
                    is-active: true
                }
            )

            (var-set next-reward-id (+ reward-id u1))
            (ok reward-id)
        )
    )
)

;; Claim a heritage reward for the family
(define-public (claim-heritage-reward (reward-id uint))
    (let
        (
            (caller tx-sender)
            (member-data (unwrap! (map-get? family-members { member: caller }) err-not-family-member))
            (family-id (get family-id member-data))
            (family-data (unwrap! (map-get? families { family-id: family-id }) err-not-found))
            (reward-data (unwrap! (map-get? heritage-rewards { reward-id: reward-id }) err-not-found))
            (existing-claim (map-get? family-reward-claims { family-id: family-id, reward-id: reward-id }))
        )
        ;; Check if reward is active
        (asserts! (get is-active reward-data) err-reward-not-unlocked)

        ;; Check if reward has already been claimed
        (asserts! (is-none existing-claim) err-reward-already-claimed)

        ;; Check if family meets score requirement
        (asserts! (>= (get total-score family-data) (get required-score reward-data)) err-insufficient-score)

        ;; Check if family meets generation requirement
        (asserts! (>= (get generation-count family-data) (get required-generations reward-data)) err-insufficient-score)

        ;; Record the claim
        (map-set family-reward-claims
            { family-id: family-id, reward-id: reward-id }
            {
                claimed: true,
                claimed-at: stacks-block-height,
                claimed-by: caller
            }
        )

        ;; Apply bonus multiplier to family score
        (let
            (
                (bonus-score (* (get total-score family-data) (get bonus-multiplier reward-data)))
                (new-total-score (+ (get total-score family-data) bonus-score))
            )
            (map-set families
                { family-id: family-id }
                (merge family-data { total-score: new-total-score })
            )

            (ok bonus-score)
        )
    )
)

;; Deactivate a heritage reward (owner only)
(define-public (deactivate-reward (reward-id uint))
    (let
        (
            (reward-data (unwrap! (map-get? heritage-rewards { reward-id: reward-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set heritage-rewards
            { reward-id: reward-id }
            (merge reward-data { is-active: false })
        )

        (ok true)
    )
)

;; read only functions

;; Get family information
(define-read-only (get-family (family-id uint))
    (ok (map-get? families { family-id: family-id }))
)

;; Get member information
(define-read-only (get-member (member principal))
    (ok (map-get? family-members { member: member }))
)

;; Get member achievement
(define-read-only (get-achievement (member principal) (achievement-id uint))
    (ok (map-get? member-achievements { member: member, achievement-id: achievement-id }))
)

;; Get member achievement count
(define-read-only (get-achievement-count (member principal))
    (ok (map-get? member-achievement-count { member: member }))
)

;; Get heritage reward information
(define-read-only (get-heritage-reward (reward-id uint))
    (ok (map-get? heritage-rewards { reward-id: reward-id }))
)

;; Check if family has claimed a reward
(define-read-only (get-reward-claim (family-id uint) (reward-id uint))
    (ok (map-get? family-reward-claims { family-id: family-id, reward-id: reward-id }))
)

;; Check if family can claim a reward
(define-read-only (can-claim-reward (family-id uint) (reward-id uint))
    (let
        (
            (family-data (unwrap! (map-get? families { family-id: family-id }) err-not-found))
            (reward-data (unwrap! (map-get? heritage-rewards { reward-id: reward-id }) err-not-found))
            (existing-claim (map-get? family-reward-claims { family-id: family-id, reward-id: reward-id }))
        )
        (ok (and
            (get is-active reward-data)
            (is-none existing-claim)
            (>= (get total-score family-data) (get required-score reward-data))
            (>= (get generation-count family-data) (get required-generations reward-data))
        ))
    )
)

;; Get family leaderboard position by comparing total scores
(define-read-only (get-family-stats (family-id uint))
    (let
        (
            (family-data (unwrap! (map-get? families { family-id: family-id }) err-not-found))
        )
        (ok {
            family-name: (get family-name family-data),
            total-score: (get total-score family-data),
            generation-count: (get generation-count family-data),
            founder: (get founder family-data)
        })
    )
)
