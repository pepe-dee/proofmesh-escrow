;; ============================================================
;; Contract: proofmesh-escrow.clar
;; Purpose : AI + human verified task escrow
;; ============================================================

;; -------------------------
;; ERRORS
;; -------------------------
(define-constant ERR-NOT-CLIENT        (err u9001))
(define-constant ERR-NOT-WORKER        (err u9002))
(define-constant ERR-NOT-ORACLE        (err u9003))
(define-constant ERR-ALREADY-FUNDED    (err u9004))
(define-constant ERR-NOT-FUNDED        (err u9005))
(define-constant ERR-ALREADY-DECIDED   (err u9006))
(define-constant ERR-NOT-APPROVED      (err u9007))

;; -------------------------
;; STATE
;; -------------------------

(define-data-var client principal tx-sender)
(define-data-var worker principal tx-sender)
(define-data-var oracle principal tx-sender)

(define-data-var funded bool false)
(define-data-var released bool false)

(define-data-var work-hash (optional (buff 32)) none)
(define-data-var ai-approved bool false)
(define-data-var human-approved bool false)

;; -------------------------
;; INITIALIZATION
;; -------------------------

(define-public (initialize
  (assigned-worker principal)
  (verification-oracle principal)
)
  (begin
    (asserts! (is-eq tx-sender (var-get client)) ERR-NOT-CLIENT)
    (asserts! (not (is-eq assigned-worker (as-contract tx-sender))) (err u1000))
    (asserts! (not (is-eq verification-oracle (as-contract tx-sender))) (err u1001))

    (var-set worker assigned-worker)
    (var-set oracle verification-oracle)

    (ok true)
  )
)

;; -------------------------
;; FUND ESCROW (STX)
;; -------------------------

(define-public (fund)
  (begin
    (asserts! (is-eq tx-sender (var-get client)) ERR-NOT-CLIENT)
    (asserts! (not (var-get funded)) ERR-ALREADY-FUNDED)

    (var-set funded true)
    (ok true)
  )
)

;; -------------------------
;; WORK SUBMISSION
;; -------------------------

(define-public (submit-work (result-hash (buff 32)))
  (begin
    (asserts! (is-eq tx-sender (var-get worker)) ERR-NOT-WORKER)
    (asserts! (var-get funded) ERR-NOT-FUNDED)
    (asserts! (is-eq (len result-hash) u32) (err u1002))

    (var-set work-hash (some result-hash))
    (ok result-hash)
  )
)

;; -------------------------
;; AI ORACLE VERIFICATION
;; -------------------------

(define-public (ai-verify (approved bool))
  (begin
    (asserts! (is-eq tx-sender (var-get oracle)) ERR-NOT-ORACLE)
    (asserts! (not (var-get released)) ERR-ALREADY-DECIDED)

    (var-set ai-approved approved)
    (ok approved)
  )
)

;; -------------------------
;; HUMAN CONFIRMATION
;; -------------------------

(define-public (human-verify (approved bool))
  (begin
    (asserts! (is-eq tx-sender (var-get client)) ERR-NOT-CLIENT)
    (asserts! (not (var-get released)) ERR-ALREADY-DECIDED)

    (var-set human-approved approved)
    (ok approved)
  )
)

;; -------------------------
;; RELEASE FUNDS
;; -------------------------

(define-public (release)
  (begin
    (asserts! (var-get funded) ERR-NOT-FUNDED)
    (asserts! (not (var-get released)) ERR-ALREADY-DECIDED)
    (asserts!
      (and (var-get ai-approved) (var-get human-approved))
      ERR-NOT-APPROVED
    )

    (var-set released true)

    ;; NOTE:
    ;; Actual STX transfer should be handled
    ;; by a dedicated vault contract

    (ok (var-get worker))
  )
)

;; -------------------------
;; READ-ONLY VIEWS
;; -------------------------

(define-read-only (escrow-status)
  {
    funded: (var-get funded),
    released: (var-get released),
    ai-approved: (var-get ai-approved),
    human-approved: (var-get human-approved),
    work-hash: (var-get work-hash)
  }
)
