;; Skill Bridge - Decentralized Skills Marketplace & Verification Protocol
;; Connect skilled professionals with opportunities through verified credentials and smart escrow

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u100))
(define-constant err-insufficient-funds (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-not-found (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-invalid-status (err u105))
(define-constant err-deadline-passed (err u106))
(define-constant err-not-verified (err u107))
(define-constant err-max-reached (err u108))
(define-constant err-invalid-rating (err u109))
(define-constant err-paused (err u110))

;; Fee Structure
(define-constant platform-fee u200) ;; 2% platform fee
(define-constant verification-fee u5000000) ;; 5 STX for skill verification
(define-constant dispute-fee u1000000) ;; 1 STX to open dispute
(define-constant premium-membership-fee u10000000) ;; 10 STX monthly
(define-constant min-gig-value u100000) ;; 0.1 STX minimum

;; Limits
(define-constant max-skills-per-user u20)
(define-constant max-milestones u10)
(define-constant max-validators u5)
(define-constant min-rating u1)
(define-constant max-rating u5)

;; Data Variables
(define-data-var total-users uint u0)
(define-data-var total-gigs uint u0)
(define-data-var total-volume uint u0)
(define-data-var total-disputes uint u0)
(define-data-var skill-counter uint u0)
(define-data-var gig-counter uint u0)
(define-data-var platform-revenue uint u0)
(define-data-var paused bool false)

;; User Profiles
(define-map users
    principal
    {
        username: (string-ascii 30),
        bio: (string-ascii 500),
        skills-count: uint,
        gigs-completed: uint,
        gigs-created: uint,
        total-earned: uint,
        total-spent: uint,
        rating: uint,
        reviews-count: uint,
        verified: bool,
        premium-until: uint,
        joined: uint
    }
)

;; Skills Registry
(define-map skills
    uint ;; skill-id
    {
        name: (string-ascii 50),
        category: (string-ascii 30),
        validators-required: uint,
        total-verified: uint
    }
)

;; User Skills with Verification
(define-map user-skills
    { user: principal, skill-id: uint }
    {
        verified: bool,
        verification-level: uint,
        verified-by: (list 5 principal),
        verified-at: uint,
        experience-years: uint,
        portfolio-uri: (string-ascii 256)
    }
)

;; Gigs (Job Postings)
(define-map gigs
    uint ;; gig-id
    {
        client: principal,
        title: (string-ascii 100),
        description: (string-ascii 1000),
        budget: uint,
        deadline: uint,
        skills-required: (list 5 uint),
        status: (string-ascii 20),
        freelancer: (optional principal),
        created-at: uint,
        started-at: uint,
        completed-at: uint
    }
)

;; Gig Proposals
(define-map proposals
    { gig-id: uint, freelancer: principal }
    {
        amount: uint,
        timeline: uint,
        message: (string-ascii 500),
        status: (string-ascii 20),
        submitted-at: uint
    }
)

;; Gig Milestones
(define-map milestones
    { gig-id: uint, milestone-id: uint }
    {
        description: (string-ascii 200),
        amount: uint,
        deadline: uint,
        status: (string-ascii 20),
        approved: bool,
        paid: bool
    }
)

;; Escrow for Gigs
(define-map escrow
    uint ;; gig-id
    {
        amount: uint,
        released: uint,
        refunded: uint,
        in-dispute: bool
    }
)

;; Reviews
(define-map reviews
    { gig-id: uint, reviewer: principal, reviewee: principal }
    {
        rating: uint,
        comment: (string-ascii 500),
        timestamp: uint
    }
)

;; Skill Validators
(define-map validators
    principal
    {
        name: (string-ascii 50),
        expertise: (list 10 uint),
        validations-count: uint,
        reputation: uint,
        active: bool
    }
)

;; Disputes
(define-map disputes
    { gig-id: uint }
    {
        opened-by: principal,
        reason: (string-ascii 500),
        status: (string-ascii 20),
        resolver: (optional principal),
        resolution: (optional (string-ascii 500)),
        opened-at: uint,
        resolved-at: uint
    }
)

;; Private Functions
(define-private (calculate-platform-fee (amount uint))
    (/ (* amount platform-fee) u10000)
)

(define-private (calculate-net-amount (amount uint))
    (- amount (calculate-platform-fee amount))
)

(define-private (update-user-rating (user principal) (new-rating uint))
    (let
        (
            (user-data (unwrap! (map-get? users user) false))
            (current-rating (get rating user-data))
            (reviews-count (get reviews-count user-data))
            (updated-rating (/ (+ (* current-rating reviews-count) new-rating) (+ reviews-count u1)))
        )
        (map-set users user
            (merge user-data {
                rating: updated-rating,
                reviews-count: (+ reviews-count u1)
            })
        )
        true
    )
)

;; Read-Only Functions
(define-read-only (get-user (user principal))
    (map-get? users user)
)

(define-read-only (get-skill (skill-id uint))
    (map-get? skills skill-id)
)

(define-read-only (get-user-skill (user principal) (skill-id uint))
    (map-get? user-skills { user: user, skill-id: skill-id })
)

(define-read-only (get-gig (gig-id uint))
    (map-get? gigs gig-id)
)

(define-read-only (get-proposal (gig-id uint) (freelancer principal))
    (map-get? proposals { gig-id: gig-id, freelancer: freelancer })
)

(define-read-only (get-escrow (gig-id uint))
    (map-get? escrow gig-id)
)

(define-read-only (get-milestone (gig-id uint) (milestone-id uint))
    (map-get? milestones { gig-id: gig-id, milestone-id: milestone-id })
)

(define-read-only (is-validator (user principal))
    (match (map-get? validators user)
        validator (get active validator)
        false
    )
)

(define-read-only (get-platform-stats)
    {
        users: (var-get total-users),
        gigs: (var-get total-gigs),
        volume: (var-get total-volume),
        disputes: (var-get total-disputes),
        revenue: (var-get platform-revenue)
    }
)

;; Public Functions

;; Create User Profile
(define-public (create-profile (username (string-ascii 30)) (bio (string-ascii 500)))
    (let
        (
            (user tx-sender)
        )
        (asserts! (is-none (map-get? users user)) err-already-exists)
        (asserts! (not (var-get paused)) err-paused)
        
        (map-set users user {
            username: username,
            bio: bio,
            skills-count: u0,
            gigs-completed: u0,
            gigs-created: u0,
            total-earned: u0,
            total-spent: u0,
            rating: u0,
            reviews-count: u0,
            verified: false,
            premium-until: u0,
            joined: u1
        })
        
        (var-set total-users (+ (var-get total-users) u1))
        (ok true)
    )
)

;; Add Skill to Profile
(define-public (add-skill (skill-id uint) (experience-years uint) (portfolio-uri (string-ascii 256)))
    (let
        (
            (user tx-sender)
            (user-data (unwrap! (map-get? users user) err-not-found))
            (skill-data (unwrap! (map-get? skills skill-id) err-not-found))
        )
        (asserts! (< (get skills-count user-data) max-skills-per-user) err-max-reached)
        
        (map-set user-skills
            { user: user, skill-id: skill-id }
            {
                verified: false,
                verification-level: u0,
                verified-by: (list),
                verified-at: u0,
                experience-years: experience-years,
                portfolio-uri: portfolio-uri
            }
        )
        
        (map-set users user
            (merge user-data {
                skills-count: (+ (get skills-count user-data) u1)
            })
        )
        
        (ok true)
    )
)

;; Request Skill Verification
(define-public (request-verification (skill-id uint))
    (let
        (
            (user tx-sender)
            (skill-info (unwrap! (map-get? user-skills { user: user, skill-id: skill-id }) err-not-found))
        )
        (asserts! (not (get verified skill-info)) err-already-exists)
        (asserts! (>= (stx-get-balance user) verification-fee) err-insufficient-funds)
        
        (try! (stx-transfer? verification-fee user (as-contract tx-sender)))
        
        (var-set platform-revenue (+ (var-get platform-revenue) verification-fee))
        
        (ok true)
    )
)

;; Verify User Skill (Validators Only)
(define-public (verify-skill (user principal) (skill-id uint))
    (let
        (
            (validator tx-sender)
            (validator-data (unwrap! (map-get? validators validator) err-unauthorized))
            (skill-info (unwrap! (map-get? user-skills { user: user, skill-id: skill-id }) err-not-found))
            (current-validators (get verified-by skill-info))
        )
        (asserts! (get active validator-data) err-unauthorized)
        (asserts! (< (len current-validators) max-validators) err-max-reached)
        
        (let
            (
                (updated-validators (unwrap! (as-max-len? (append current-validators validator) u5) err-max-reached))
                (verification-level (len updated-validators))
            )
            (map-set user-skills
                { user: user, skill-id: skill-id }
                (merge skill-info {
                    verified: (>= verification-level u3),
                    verification-level: verification-level,
                    verified-by: updated-validators,
                    verified-at: u1
                })
            )
            
            (map-set validators validator
                (merge validator-data {
                    validations-count: (+ (get validations-count validator-data) u1),
                    reputation: (+ (get reputation validator-data) u1)
                })
            )
            
            (ok true)
        )
    )
)

;; Create Gig
(define-public (create-gig (title (string-ascii 100)) (description (string-ascii 1000)) (budget uint) (deadline uint) (skills-required (list 5 uint)))
    (let
        (
            (client tx-sender)
            (gig-id (+ (var-get gig-counter) u1))
            (user-data (unwrap! (map-get? users client) err-not-found))
        )
        (asserts! (>= budget min-gig-value) err-invalid-amount)
        (asserts! (> deadline u1) err-deadline-passed)
        (asserts! (not (var-get paused)) err-paused)
        
        (map-set gigs gig-id {
            client: client,
            title: title,
            description: description,
            budget: budget,
            deadline: deadline,
            skills-required: skills-required,
            status: "open",
            freelancer: none,
            created-at: u1,
            started-at: u0,
            completed-at: u0
        })
        
        (map-set users client
            (merge user-data {
                gigs-created: (+ (get gigs-created user-data) u1)
            })
        )
        
        (var-set gig-counter gig-id)
        (var-set total-gigs (+ (var-get total-gigs) u1))
        
        (ok gig-id)
    )
)

;; Submit Proposal
(define-public (submit-proposal (gig-id uint) (amount uint) (timeline uint) (message (string-ascii 500)))
    (let
        (
            (freelancer tx-sender)
            (gig (unwrap! (map-get? gigs gig-id) err-not-found))
            (user-data (unwrap! (map-get? users freelancer) err-not-found))
        )
        (asserts! (is-eq (get status gig) "open") err-invalid-status)
        (asserts! (not (is-eq (get client gig) freelancer)) err-unauthorized)
        (asserts! (<= amount (get budget gig)) err-invalid-amount)
        (asserts! (<= timeline (get deadline gig)) err-deadline-passed)
        
        (map-set proposals
            { gig-id: gig-id, freelancer: freelancer }
            {
                amount: amount,
                timeline: timeline,
                message: message,
                status: "pending",
                submitted-at: u1
            }
        )
        
        (ok true)
    )
)

;; Accept Proposal and Start Gig
(define-public (accept-proposal (gig-id uint) (freelancer principal))
    (let
        (
            (client tx-sender)
            (gig (unwrap! (map-get? gigs gig-id) err-not-found))
            (proposal (unwrap! (map-get? proposals { gig-id: gig-id, freelancer: freelancer }) err-not-found))
            (amount (get amount proposal))
        )
        (asserts! (is-eq client (get client gig)) err-unauthorized)
        (asserts! (is-eq (get status gig) "open") err-invalid-status)
        (asserts! (>= (stx-get-balance client) amount) err-insufficient-funds)
        
        ;; Transfer funds to escrow
        (try! (stx-transfer? amount client (as-contract tx-sender)))
        
        ;; Update gig
        (map-set gigs gig-id
            (merge gig {
                status: "in-progress",
                freelancer: (some freelancer),
                started-at: u1
            })
        )
        
        ;; Update proposal
        (map-set proposals
            { gig-id: gig-id, freelancer: freelancer }
            (merge proposal { status: "accepted" })
        )
        
        ;; Create escrow
        (map-set escrow gig-id {
            amount: amount,
            released: u0,
            refunded: u0,
            in-dispute: false
        })
        
        (var-set total-volume (+ (var-get total-volume) amount))
        
        (ok true)
    )
)

;; Complete Gig and Release Payment
(define-public (complete-gig (gig-id uint))
    (let
        (
            (client tx-sender)
            (gig (unwrap! (map-get? gigs gig-id) err-not-found))
            (freelancer-principal (unwrap! (get freelancer gig) err-not-found))
            (escrow-data (unwrap! (map-get? escrow gig-id) err-not-found))
            (amount (get amount escrow-data))
            (fee (calculate-platform-fee amount))
            (net-amount (calculate-net-amount amount))
            (freelancer-data (unwrap! (map-get? users freelancer-principal) err-not-found))
            (client-data (unwrap! (map-get? users client) err-not-found))
        )
        (asserts! (is-eq client (get client gig)) err-unauthorized)
        (asserts! (is-eq (get status gig) "in-progress") err-invalid-status)
        (asserts! (not (get in-dispute escrow-data)) err-invalid-status)
        
        ;; Transfer payment to freelancer
        (try! (as-contract (stx-transfer? net-amount tx-sender freelancer-principal)))
        
        ;; Update gig
        (map-set gigs gig-id
            (merge gig {
                status: "completed",
                completed-at: u1
            })
        )
        
        ;; Update escrow
        (map-set escrow gig-id
            (merge escrow-data {
                released: amount
            })
        )
        
        ;; Update user stats
        (map-set users freelancer-principal
            (merge freelancer-data {
                gigs-completed: (+ (get gigs-completed freelancer-data) u1),
                total-earned: (+ (get total-earned freelancer-data) net-amount)
            })
        )
        
        (map-set users client
            (merge client-data {
                total-spent: (+ (get total-spent client-data) amount)
            })
        )
        
        (var-set platform-revenue (+ (var-get platform-revenue) fee))
        
        (ok true)
    )
)

;; Submit Review
(define-public (submit-review (gig-id uint) (reviewee principal) (rating uint) (comment (string-ascii 500)))
    (let
        (
            (reviewer tx-sender)
            (gig (unwrap! (map-get? gigs gig-id) err-not-found))
        )
        (asserts! (is-eq (get status gig) "completed") err-invalid-status)
        (asserts! (or (is-eq reviewer (get client gig)) 
                     (is-eq reviewer (unwrap! (get freelancer gig) err-not-found))) err-unauthorized)
        (asserts! (not (is-eq reviewer reviewee)) err-unauthorized)
        (asserts! (and (>= rating min-rating) (<= rating max-rating)) err-invalid-rating)
        
        (map-set reviews
            { gig-id: gig-id, reviewer: reviewer, reviewee: reviewee }
            {
                rating: rating,
                comment: comment,
                timestamp: u1
            }
        )
        
        (update-user-rating reviewee rating)
        
        (ok true)
    )
)

;; Open Dispute
(define-public (open-dispute (gig-id uint) (reason (string-ascii 500)))
    (let
        (
            (disputer tx-sender)
            (gig (unwrap! (map-get? gigs gig-id) err-not-found))
            (escrow-data (unwrap! (map-get? escrow gig-id) err-not-found))
        )
        (asserts! (is-eq (get status gig) "in-progress") err-invalid-status)
        (asserts! (or (is-eq disputer (get client gig))
                     (is-eq disputer (unwrap! (get freelancer gig) err-not-found))) err-unauthorized)
        (asserts! (>= (stx-get-balance disputer) dispute-fee) err-insufficient-funds)
        
        (try! (stx-transfer? dispute-fee disputer (as-contract tx-sender)))
        
        (map-set disputes
            { gig-id: gig-id }
            {
                opened-by: disputer,
                reason: reason,
                status: "open",
                resolver: none,
                resolution: none,
                opened-at: u1,
                resolved-at: u0
            }
        )
        
        (map-set escrow gig-id
            (merge escrow-data {
                in-dispute: true
            })
        )
        
        (var-set total-disputes (+ (var-get total-disputes) u1))
        (var-set platform-revenue (+ (var-get platform-revenue) dispute-fee))
        
        (ok true)
    )
)

;; Purchase Premium Membership
(define-public (purchase-premium)
    (let
        (
            (user tx-sender)
            (user-data (unwrap! (map-get? users user) err-not-found))
        )
        (asserts! (>= (stx-get-balance user) premium-membership-fee) err-insufficient-funds)
        
        (try! (stx-transfer? premium-membership-fee user (as-contract tx-sender)))
        
        (map-set users user
            (merge user-data {
                premium-until: (+ u1 u4320), ;; ~30 days
                verified: true
            })
        )
        
        (var-set platform-revenue (+ (var-get platform-revenue) premium-membership-fee))
        
        (ok true)
    )
)

;; Admin Functions

;; Create New Skill Category
(define-public (create-skill-category (name (string-ascii 50)) (category (string-ascii 30)) (validators-required uint))
    (let
        (
            (skill-id (+ (var-get skill-counter) u1))
        )
        (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
        
        (map-set skills skill-id {
            name: name,
            category: category,
            validators-required: validators-required,
            total-verified: u0
        })
        
        (var-set skill-counter skill-id)
        (ok skill-id)
    )
)

;; Add Validator
(define-public (add-validator (validator principal) (name (string-ascii 50)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
        
        (map-set validators validator {
            name: name,
            expertise: (list),
            validations-count: u0,
            reputation: u100,
            active: true
        })
        
        (ok true)
    )
)

;; Pause/Resume Platform
(define-public (set-pause (pause bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
        (var-set paused pause)
        (ok pause)
    )
)

;; Withdraw Platform Fees
(define-public (withdraw-fees (amount uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
        (asserts! (<= amount (var-get platform-revenue)) err-insufficient-funds)
        
        (try! (as-contract (stx-transfer? amount tx-sender contract-owner)))
        (var-set platform-revenue (- (var-get platform-revenue) amount))
        
        (ok amount)
    )
)