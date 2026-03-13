;; LearnAid - Refugee Education Access DAO
;; A decentralized platform for providing learning grants to displaced individuals

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-insufficient-funds (err u104))
(define-constant err-already-exists (err u105))
(define-constant err-invalid-status (err u106))
(define-constant err-voting-closed (err u107))
(define-constant err-already-voted (err u108))
(define-constant err-invalid-milestone (err u109))
(define-constant err-not-validator (err u110))
(define-constant err-milestone-not-ready (err u111))
(define-constant err-grant-not-active (err u112))

;; Voting thresholds and timeframes
(define-constant minimum-quorum u30) ;; 30% of total voting power
(define-constant voting-period-blocks u1440) ;; Approximately 10 days
(define-constant validator-reward-rate u5) ;; 5% of validation amount

;; Data Variables
(define-data-var next-grant-id uint u1)
(define-data-var next-proposal-id uint u1)
(define-data-var next-milestone-id uint u1)
(define-data-var total-grants-funded uint u0)
(define-data-var total-amount-distributed uint u0)
(define-data-var treasury-balance uint u0)
(define-data-var emergency-pause bool false)

;; Grant status enumeration
(define-constant status-pending u1)
(define-constant status-under-review u2)
(define-constant status-approved u3)
(define-constant status-active u4)
(define-constant status-completed u5)
(define-constant status-rejected u6)
(define-constant status-cancelled u7)

;; Education categories
(define-constant category-language u1)
(define-constant category-vocational u2)
(define-constant category-university u3)
(define-constant category-certification u4)
(define-constant category-skills u5)

;; Data Maps

;; Grant applications storage
(define-map grants
  { grant-id: uint }
  {
    applicant: principal,
    amount-requested: uint,
    amount-funded: uint,
    category: uint,
    status: uint,
    title: (string-ascii 100),
    description: (string-ascii 500),
    created-at: uint,
    approved-at: uint,
    completed-at: uint,
    milestones-total: uint,
    milestones-completed: uint,
    votes-for: uint,
    votes-against: uint
  }
)

;; Applicant profiles
(define-map applicants
  { applicant: principal }
  {
    name: (string-ascii 50),
    registration-date: uint,
    total-grants-received: uint,
    total-amount-received: uint,
    active-grants: uint,
    completed-grants: uint,
    verification-status: bool
  }
)

;; Donor contributions and recognition
(define-map donors
  { donor: principal }
  {
    total-contributed: uint,
    contribution-count: uint,
    first-contribution: uint,
    last-contribution: uint,
    governance-tokens: uint
  }
)

;; Milestone tracking
(define-map milestones
  { milestone-id: uint }
  {
    grant-id: uint,
    sequence-number: uint,
    amount: uint,
    description: (string-ascii 200),
    verification-required: bool,
    completed: bool,
    verified-by: (optional principal),
    completed-at: uint
  }
)

;; Validator network
(define-map validators
  { validator: principal }
  {
    reputation-score: uint,
    total-validations: uint,
    successful-validations: uint,
    rewards-earned: uint,
    active: bool,
    registered-at: uint
  }
)

;; Governance proposals
(define-map proposals
  { proposal-id: uint }
  {
    proposer: principal,
    proposal-type: uint,
    target-grant-id: uint,
    amount: uint,
    description: (string-ascii 300),
    votes-for: uint,
    votes-against: uint,
    created-at: uint,
    voting-ends-at: uint,
    executed: bool,
    passed: bool
  }
)

;; Vote tracking to prevent double voting
(define-map votes
  { proposal-id: uint, voter: principal }
  { vote-weight: uint, vote-for: bool }
)

;; Grant funding sources
(define-map grant-funders
  { grant-id: uint, funder: principal }
  { amount: uint, timestamp: uint }
)

;; Validation submissions
(define-map validations
  { milestone-id: uint, validator: principal }
  { approved: bool, timestamp: uint, notes: (string-ascii 200) }
)

;; Private Functions

(define-private (calculate-governance-tokens (amount uint))
  ;; 1 STX contribution = 100 governance tokens
  (* amount u100)
)

(define-private (check-quorum (votes-total uint))
  (let
    (
      (total-possible-votes (var-get total-grants-funded))
    )
    (>= (* votes-total u100) (* total-possible-votes minimum-quorum))
  )
)

(define-private (increment-grant-id)
  (let
    (
      (current-id (var-get next-grant-id))
    )
    (var-set next-grant-id (+ current-id u1))
    current-id
  )
)

(define-private (increment-proposal-id)
  (let
    (
      (current-id (var-get next-proposal-id))
    )
    (var-set next-proposal-id (+ current-id u1))
    current-id
  )
)

(define-private (increment-milestone-id)
  (let
    (
      (current-id (var-get next-milestone-id))
    )
    (var-set next-milestone-id (+ current-id u1))
    current-id
  )
)

;; Public Functions

;; Applicant Management

(define-public (register-applicant (name (string-ascii 50)))
  (let
    (
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? applicants { applicant: caller })) err-already-exists)
    (ok (map-set applicants
      { applicant: caller }
      {
        name: name,
        registration-date: stacks-block-height,
        total-grants-received: u0,
        total-amount-received: u0,
        active-grants: u0,
        completed-grants: u0,
        verification-status: false
      }
    ))
  )
)

(define-public (verify-applicant (applicant principal))
  (let
    (
      (applicant-data (unwrap! (map-get? applicants { applicant: applicant }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set applicants
      { applicant: applicant }
      (merge applicant-data { verification-status: true })
    ))
  )
)

;; Grant Application and Management

(define-public (submit-grant-application 
  (amount uint)
  (category uint)
  (title (string-ascii 100))
  (description (string-ascii 500))
  )
  (let
    (
      (grant-id (increment-grant-id))
      (caller tx-sender)
      (applicant-data (unwrap! (map-get? applicants { applicant: caller }) err-not-found))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (get verification-status applicant-data) err-unauthorized)
    (asserts! (not (var-get emergency-pause)) err-invalid-status)
    
    (map-set grants
      { grant-id: grant-id }
      {
        applicant: caller,
        amount-requested: amount,
        amount-funded: u0,
        category: category,
        status: status-pending,
        title: title,
        description: description,
        created-at: stacks-block-height,
        approved-at: u0,
        completed-at: u0,
        milestones-total: u0,
        milestones-completed: u0,
        votes-for: u0,
        votes-against: u0
      }
    )
    
    (ok grant-id)
  )
)

(define-public (update-grant-status (grant-id uint) (new-status uint))
  (let
    (
      (grant-data (unwrap! (map-get? grants { grant-id: grant-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set grants
      { grant-id: grant-id }
      (merge grant-data { status: new-status })
    ))
  )
)

;; Donation and Funding

(define-public (contribute-to-treasury (amount uint))
  (let
    (
      (caller tx-sender)
      (donor-data (default-to 
        {
          total-contributed: u0,
          contribution-count: u0,
          first-contribution: stacks-block-height,
          last-contribution: u0,
          governance-tokens: u0
        }
        (map-get? donors { donor: caller })
      ))
      (tokens-earned (calculate-governance-tokens amount))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (try! (stx-transfer? amount caller (as-contract tx-sender)))
    
    (var-set treasury-balance (+ (var-get treasury-balance) amount))
    
    (map-set donors
      { donor: caller }
      {
        total-contributed: (+ (get total-contributed donor-data) amount),
        contribution-count: (+ (get contribution-count donor-data) u1),
        first-contribution: (get first-contribution donor-data),
        last-contribution: stacks-block-height,
        governance-tokens: (+ (get governance-tokens donor-data) tokens-earned)
      }
    )
    
    (ok amount)
  )
)

(define-public (fund-specific-grant (grant-id uint) (amount uint))
  (let
    (
      (caller tx-sender)
      (grant-data (unwrap! (map-get? grants { grant-id: grant-id }) err-not-found))
      (donor-data (default-to 
        {
          total-contributed: u0,
          contribution-count: u0,
          first-contribution: stacks-block-height,
          last-contribution: u0,
          governance-tokens: u0
        }
        (map-get? donors { donor: caller })
      ))
      (tokens-earned (calculate-governance-tokens amount))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (is-eq (get status grant-data) status-approved) err-invalid-status)
    (try! (stx-transfer? amount caller (as-contract tx-sender)))
    
    (map-set grants
      { grant-id: grant-id }
      (merge grant-data 
        { 
          amount-funded: (+ (get amount-funded grant-data) amount),
          status: (if (>= (+ (get amount-funded grant-data) amount) (get amount-requested grant-data))
            status-active
            (get status grant-data)
          )
        }
      )
    )
    
    (map-set grant-funders
      { grant-id: grant-id, funder: caller }
      { amount: amount, timestamp: stacks-block-height }
    )
    
    (map-set donors
      { donor: caller }
      {
        total-contributed: (+ (get total-contributed donor-data) amount),
        contribution-count: (+ (get contribution-count donor-data) u1),
        first-contribution: (get first-contribution donor-data),
        last-contribution: stacks-block-height,
        governance-tokens: (+ (get governance-tokens donor-data) tokens-earned)
      }
    )
    
    (ok amount)
  )
)

;; Milestone Management

(define-public (create-milestone 
  (grant-id uint)
  (sequence-number uint)
  (amount uint)
  (description (string-ascii 200))
  (verification-required bool)
  )
  (let
    (
      (milestone-id (increment-milestone-id))
      (grant-data (unwrap! (map-get? grants { grant-id: grant-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get applicant grant-data)) err-unauthorized)
    (asserts! (is-eq (get status grant-data) status-active) err-grant-not-active)
    
    (map-set milestones
      { milestone-id: milestone-id }
      {
        grant-id: grant-id,
        sequence-number: sequence-number,
        amount: amount,
        description: description,
        verification-required: verification-required,
        completed: false,
        verified-by: none,
        completed-at: u0
      }
    )
    
    (map-set grants
      { grant-id: grant-id }
      (merge grant-data { milestones-total: (+ (get milestones-total grant-data) u1) })
    )
    
    (ok milestone-id)
  )
)

(define-public (complete-milestone (milestone-id uint))
  (let
    (
      (milestone-data (unwrap! (map-get? milestones { milestone-id: milestone-id }) err-not-found))
      (grant-data (unwrap! (map-get? grants { grant-id: (get grant-id milestone-data) }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get applicant grant-data)) err-unauthorized)
    (asserts! (not (get completed milestone-data)) err-invalid-status)
    
    (if (get verification-required milestone-data)
      (ok (map-set milestones
        { milestone-id: milestone-id }
        (merge milestone-data { completed: true })
      ))
      (begin
        (map-set milestones
          { milestone-id: milestone-id }
          (merge milestone-data { completed: true, completed-at: stacks-block-height })
        )
        (try! (disburse-milestone-funds milestone-id))
        (ok true)
      )
    )
  )
)

;; Validator Functions

(define-public (register-validator)
  (let
    (
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? validators { validator: caller })) err-already-exists)
    (ok (map-set validators
      { validator: caller }
      {
        reputation-score: u100,
        total-validations: u0,
        successful-validations: u0,
        rewards-earned: u0,
        active: true,
        registered-at: stacks-block-height
      }
    ))
  )
)

(define-public (validate-milestone (milestone-id uint) (approved bool) (notes (string-ascii 200)))
  (let
    (
      (caller tx-sender)
      (validator-data (unwrap! (map-get? validators { validator: caller }) err-not-validator))
      (milestone-data (unwrap! (map-get? milestones { milestone-id: milestone-id }) err-not-found))
      (grant-data (unwrap! (map-get? grants { grant-id: (get grant-id milestone-data) }) err-not-found))
    )
    (asserts! (get active validator-data) err-unauthorized)
    (asserts! (get verification-required milestone-data) err-invalid-milestone)
    (asserts! (get completed milestone-data) err-milestone-not-ready)
    (asserts! (is-none (get verified-by milestone-data)) err-already-exists)
    
    (map-set validations
      { milestone-id: milestone-id, validator: caller }
      { approved: approved, timestamp: stacks-block-height, notes: notes }
    )
    
    (map-set milestones
      { milestone-id: milestone-id }
      (merge milestone-data 
        { 
          verified-by: (some caller),
          completed-at: (if approved stacks-block-height u0)
        }
      )
    )
    
    (if approved
      (begin
        (try! (disburse-milestone-funds milestone-id))
        (try! (reward-validator caller (get amount milestone-data)))
        (ok true)
      )
      (ok false)
    )
  )
)

(define-private (reward-validator (validator principal) (validation-amount uint))
  (let
    (
      (validator-data (unwrap! (map-get? validators { validator: validator }) err-not-validator))
      (reward-amount (/ (* validation-amount validator-reward-rate) u100))
    )
    (if (<= reward-amount (var-get treasury-balance))
      (begin
        (try! (as-contract (stx-transfer? reward-amount tx-sender validator)))
        (var-set treasury-balance (- (var-get treasury-balance) reward-amount))
        (map-set validators
          { validator: validator }
          (merge validator-data 
            {
              total-validations: (+ (get total-validations validator-data) u1),
              successful-validations: (+ (get successful-validations validator-data) u1),
              rewards-earned: (+ (get rewards-earned validator-data) reward-amount),
              reputation-score: (+ (get reputation-score validator-data) u10)
            }
          )
        )
        (ok reward-amount)
      )
      (ok u0)
    )
  )
)

(define-private (disburse-milestone-funds (milestone-id uint))
  (let
    (
      (milestone-data (unwrap! (map-get? milestones { milestone-id: milestone-id }) err-not-found))
      (grant-data (unwrap! (map-get? grants { grant-id: (get grant-id milestone-data) }) err-not-found))
      (applicant (get applicant grant-data))
      (amount (get amount milestone-data))
    )
    (asserts! (is-eq (get status grant-data) status-active) err-grant-not-active)
    (try! (as-contract (stx-transfer? amount tx-sender applicant)))
    
    (let
      (
        (applicant-data (unwrap! (map-get? applicants { applicant: applicant }) err-not-found))
      )
      (map-set applicants
        { applicant: applicant }
        (merge applicant-data 
          { total-amount-received: (+ (get total-amount-received applicant-data) amount) }
        )
      )
    )
    
    (map-set grants
      { grant-id: (get grant-id milestone-data) }
      (merge grant-data 
        { 
          milestones-completed: (+ (get milestones-completed grant-data) u1),
          status: (if (is-eq (+ (get milestones-completed grant-data) u1) (get milestones-total grant-data))
            status-completed
            status-active
          )
        }
      )
    )
    
    (var-set total-amount-distributed (+ (var-get total-amount-distributed) amount))
    
    (ok amount)
  )
)

;; Governance Functions

(define-public (create-proposal 
  (proposal-type uint)
  (target-grant-id uint)
  (amount uint)
  (description (string-ascii 300))
  )
  (let
    (
      (proposal-id (increment-proposal-id))
      (caller tx-sender)
      (donor-data (unwrap! (map-get? donors { donor: caller }) err-unauthorized))
    )
    (asserts! (>= (get governance-tokens donor-data) u1000) err-unauthorized)
    
    (map-set proposals
      { proposal-id: proposal-id }
      {
        proposer: caller,
        proposal-type: proposal-type,
        target-grant-id: target-grant-id,
        amount: amount,
        description: description,
        votes-for: u0,
        votes-against: u0,
        created-at: stacks-block-height,
        voting-ends-at: (+ stacks-block-height voting-period-blocks),
        executed: false,
        passed: false
      }
    )
    
    (ok proposal-id)
  )
)

(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
  (let
    (
      (caller tx-sender)
      (proposal-data (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (donor-data (unwrap! (map-get? donors { donor: caller }) err-unauthorized))
      (vote-weight (get governance-tokens donor-data))
    )
    (asserts! (< stacks-block-height (get voting-ends-at proposal-data)) err-voting-closed)
    (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: caller })) err-already-voted)
    (asserts! (> vote-weight u0) err-unauthorized)
    
    (map-set votes
      { proposal-id: proposal-id, voter: caller }
      { vote-weight: vote-weight, vote-for: vote-for }
    )
    
    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal-data 
        {
          votes-for: (if vote-for (+ (get votes-for proposal-data) vote-weight) (get votes-for proposal-data)),
          votes-against: (if vote-for (get votes-against proposal-data) (+ (get votes-against proposal-data) vote-weight))
        }
      )
    )
    
    (ok true)
  )
)

(define-public (execute-proposal (proposal-id uint))
  (let
    (
      (proposal-data (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (total-votes (+ (get votes-for proposal-data) (get votes-against proposal-data)))
    )
    (asserts! (>= stacks-block-height (get voting-ends-at proposal-data)) err-voting-closed)
    (asserts! (not (get executed proposal-data)) err-already-exists)
    (asserts! (check-quorum total-votes) err-unauthorized)
    
    (let
      (
        (passed (> (get votes-for proposal-data) (get votes-against proposal-data)))
      )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal-data { executed: true, passed: passed })
      )
      
      (if passed
        (begin
          (try! (update-grant-status (get target-grant-id proposal-data) status-approved))
          (ok passed)
        )
        (ok passed)
      )
    )
  )
)

;; Emergency Controls

(define-public (toggle-emergency-pause)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set emergency-pause (not (var-get emergency-pause))))
  )
)

;; Read-only Functions

(define-read-only (get-grant (grant-id uint))
  (map-get? grants { grant-id: grant-id })
)

(define-read-only (get-applicant (applicant principal))
  (map-get? applicants { applicant: applicant })
)

(define-read-only (get-donor (donor principal))
  (map-get? donors { donor: donor })
)

(define-read-only (get-milestone (milestone-id uint))
  (map-get? milestones { milestone-id: milestone-id })
)

(define-read-only (get-validator (validator principal))
  (map-get? validators { validator: validator })
)

(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

(define-read-only (get-treasury-balance)
  (var-get treasury-balance)
)

(define-read-only (get-total-distributed)
  (var-get total-amount-distributed)
)

(define-read-only (get-contract-stats)
  {
    total-grants: (- (var-get next-grant-id) u1),
    total-distributed: (var-get total-amount-distributed),
    treasury-balance: (var-get treasury-balance),
    emergency-pause: (var-get emergency-pause)
  }
)

;; title: learn-aid-core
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

;; public functions
;;

;; read only functions
;;

;; private functions
;;

