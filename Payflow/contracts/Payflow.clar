;; Payflow - Smart Payment Management System
;; A decentralized protocol for streamlined payment workflows on Stacks

;; Constants
(define-constant owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-record-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-record-finalized (err u103))
(define-constant err-invalid-params (err u104))
(define-constant err-record-lapsed (err u105))

;; Data Variables
(define-data-var record-nonce uint u0)

;; Record State Types
(define-constant state-pending u0)
(define-constant state-fulfilled u1)
(define-constant state-cancelled u2)

;; Data Maps
(define-map records
  { record-id: uint }
  {
    receiver: principal,
    sender: (optional principal),
    amount: uint,
    memo: (string-ascii 256),
    state: uint,
    initiated: uint,
    deadline: uint,
    fulfilled: (optional uint),
    fulfiller: (optional principal)
  }
)

(define-map receiver-records
  { receiver: principal, record-id: uint }
  { enabled: bool }
)

(define-map sender-records
  { sender: principal, record-id: uint }
  { enabled: bool }
)

;; Read-only functions

(define-read-only (get-record (record-id uint))
  (map-get? records { record-id: record-id })
)

(define-read-only (get-record-nonce)
  (var-get record-nonce)
)

(define-read-only (is-fulfilled (record-id uint))
  (match (map-get? records { record-id: record-id })
    record (is-eq (get state record) state-fulfilled)
    false
  )
)

(define-read-only (is-lapsed (record-id uint))
  (match (map-get? records { record-id: record-id })
    record (> stacks-block-height (get deadline record))
    false
  )
)

;; Public functions

(define-public (create-record 
  (amount uint)
  (memo (string-ascii 256))
  (deadline uint)
  (sender (optional principal))
)
  (let
    (
      (record-id (+ (var-get record-nonce) u1))
    )
    (asserts! (> amount u0) err-invalid-params)
    (asserts! (> deadline stacks-block-height) err-invalid-params)
    
    (map-set records
      { record-id: record-id }
      {
        receiver: tx-sender,
        sender: sender,
        amount: amount,
        memo: memo,
        state: state-pending,
        initiated: stacks-block-height,
        deadline: deadline,
        fulfilled: none,
        fulfiller: none
      }
    )
    
    (map-set receiver-records
      { receiver: tx-sender, record-id: record-id }
      { enabled: true }
    )
    
    ;; If sender is specified, add to their record list
    (match sender
      designated-sender (map-set sender-records
        { sender: designated-sender, record-id: record-id }
        { enabled: true }
      )
      true
    )
    
    (var-set record-nonce record-id)
    (ok record-id)
  )
)

(define-public (fulfill-record (record-id uint))
  (let
    (
      (record (unwrap! (map-get? records { record-id: record-id }) err-record-not-found))
      (amount (get amount record))
    )
    ;; Check record is not already fulfilled
    (asserts! (is-eq (get state record) state-pending) err-record-finalized)
    
    ;; Check record is not lapsed
    (asserts! (<= stacks-block-height (get deadline record)) err-record-lapsed)
    
    ;; If sender is specified, ensure only they can fulfill
    (match (get sender record)
      designated-sender (asserts! (is-eq tx-sender designated-sender) err-unauthorized)
      true
    )
    
    ;; Transfer STX from fulfiller to receiver
    (try! (stx-transfer? amount tx-sender (get receiver record)))
    
    ;; Update record state
    (map-set records
      { record-id: record-id }
      (merge record {
        state: state-fulfilled,
        fulfilled: (some stacks-block-height),
        fulfiller: (some tx-sender)
      })
    )
    
    ;; Add to sender's fulfilled records if not already tracked
    (map-set sender-records
      { sender: tx-sender, record-id: record-id }
      { enabled: true }
    )
    
    (ok true)
  )
)

(define-public (cancel-record (record-id uint))
  (let
    (
      (record (unwrap! (map-get? records { record-id: record-id }) err-record-not-found))
    )
    ;; Only receiver can cancel
    (asserts! (is-eq tx-sender (get receiver record)) err-unauthorized)
    
    ;; Can only cancel pending records
    (asserts! (is-eq (get state record) state-pending) err-record-finalized)
    
    ;; Update record state
    (map-set records
      { record-id: record-id }
      (merge record { state: state-cancelled })
    )
    
    (ok true)
  )
)

(define-public (update-deadline (record-id uint) (new-deadline uint))
  (let
    (
      (record (unwrap! (map-get? records { record-id: record-id }) err-record-not-found))
    )
    ;; Only receiver can update
    (asserts! (is-eq tx-sender (get receiver record)) err-unauthorized)
    
    ;; Can only update pending records
    (asserts! (is-eq (get state record) state-pending) err-record-finalized)
    
    ;; New deadline must be in the future
    (asserts! (> new-deadline stacks-block-height) err-invalid-params)
    
    ;; Update deadline
    (map-set records
      { record-id: record-id }
      (merge record { deadline: new-deadline })
    )
    
    (ok true)
  )
)