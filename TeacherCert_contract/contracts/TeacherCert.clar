;; title: TeacherCert
;; version: 1.0.0
;; summary: A smart contract for verifying teaching credentials, endorsements, and background clearances
;; description: This contract allows authorized entities to issue and manage teacher certifications,
;; including credentials, subject endorsements, and background clearances on the Stacks blockchain.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ALREADY-EXISTS (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-EXPIRED (err u103))
(define-constant ERR-INVALID-CLEARANCE (err u104))

;; data vars
;;
(define-data-var contract-admin principal CONTRACT-OWNER)

;; data maps
;;

;; Map to store authorized verifiers (educational institutions, licensing boards)
(define-map authorized-verifiers
    principal
    {
        name: (string-ascii 100),
        active: bool
    }
)

;; Map to store teacher credentials
(define-map teacher-credentials
    principal
    {
        teacher-id: (string-ascii 50),
        full-name: (string-ascii 100),
        credential-type: (string-ascii 50), ;; e.g., "Elementary", "Secondary", "Special Education"
        issued-by: principal,
        issue-date: uint,
        expiry-date: uint,
        active: bool
    }
)

;; Map to store subject endorsements
(define-map teacher-endorsements
    {teacher: principal, subject: (string-ascii 50)}
    {
        endorsement-level: (string-ascii 50), ;; e.g., "Basic", "Advanced", "Specialist"
        issued-by: principal,
        issue-date: uint,
        expiry-date: uint,
        active: bool
    }
)

;; Map to store background clearances
(define-map background-clearances
    principal
    {
        clearance-type: (string-ascii 50), ;; e.g., "FBI", "State", "Child Abuse"
        clearance-status: (string-ascii 20), ;; "Clear", "Pending", "Flagged"
        issued-by: principal,
        issue-date: uint,
        expiry-date: uint,
        active: bool
    }
)

;; public functions
;;

;; Admin function to add authorized verifiers
(define-public (add-verifier (verifier principal) (name (string-ascii 100)))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-NOT-AUTHORIZED)
        (ok (map-set authorized-verifiers
            verifier
            {
                name: name,
                active: true
            }
        ))
    )
)

;; Admin function to remove/deactivate a verifier
(define-public (deactivate-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-NOT-AUTHORIZED)
        (match (map-get? authorized-verifiers verifier)
            verifier-data (ok (map-set authorized-verifiers
                verifier
                (merge verifier-data {active: false})
            ))
            ERR-NOT-FOUND
        )
    )
)

;; Issue a teaching credential
(define-public (issue-credential
    (teacher principal)
    (teacher-id (string-ascii 50))
    (full-name (string-ascii 100))
    (credential-type (string-ascii 50))
    (issue-date uint)
    (expiry-date uint))
    (begin
        (asserts! (is-authorized-verifier tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (is-none (map-get? teacher-credentials teacher)) ERR-ALREADY-EXISTS)
        (ok (map-set teacher-credentials
            teacher
            {
                teacher-id: teacher-id,
                full-name: full-name,
                credential-type: credential-type,
                issued-by: tx-sender,
                issue-date: issue-date,
                expiry-date: expiry-date,
                active: true
            }
        ))
    )
)

;; Update an existing credential (e.g., renewal)
(define-public (renew-credential
    (teacher principal)
    (new-expiry-date uint))
    (begin
        (asserts! (is-authorized-verifier tx-sender) ERR-NOT-AUTHORIZED)
        (match (map-get? teacher-credentials teacher)
            credential (ok (map-set teacher-credentials
                teacher
                (merge credential {
                    expiry-date: new-expiry-date,
                    active: true
                })
            ))
            ERR-NOT-FOUND
        )
    )
)

;; Revoke a credential
(define-public (revoke-credential (teacher principal))
    (begin
        (asserts! (is-authorized-verifier tx-sender) ERR-NOT-AUTHORIZED)
        (match (map-get? teacher-credentials teacher)
            credential (ok (map-set teacher-credentials
                teacher
                (merge credential {active: false})
            ))
            ERR-NOT-FOUND
        )
    )
)

;; Issue a subject endorsement
(define-public (issue-endorsement
    (teacher principal)
    (subject (string-ascii 50))
    (endorsement-level (string-ascii 50))
    (issue-date uint)
    (expiry-date uint))
    (begin
        (asserts! (is-authorized-verifier tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (is-none (map-get? teacher-endorsements {teacher: teacher, subject: subject})) ERR-ALREADY-EXISTS)
        (ok (map-set teacher-endorsements
            {teacher: teacher, subject: subject}
            {
                endorsement-level: endorsement-level,
                issued-by: tx-sender,
                issue-date: issue-date,
                expiry-date: expiry-date,
                active: true
            }
        ))
    )
)

;; Revoke a subject endorsement
(define-public (revoke-endorsement (teacher principal) (subject (string-ascii 50)))
    (begin
        (asserts! (is-authorized-verifier tx-sender) ERR-NOT-AUTHORIZED)
        (match (map-get? teacher-endorsements {teacher: teacher, subject: subject})
            endorsement (ok (map-set teacher-endorsements
                {teacher: teacher, subject: subject}
                (merge endorsement {active: false})
            ))
            ERR-NOT-FOUND
        )
    )
)

;; Issue a background clearance
(define-public (issue-clearance
    (teacher principal)
    (clearance-type (string-ascii 50))
    (clearance-status (string-ascii 20))
    (issue-date uint)
    (expiry-date uint))
    (begin
        (asserts! (is-authorized-verifier tx-sender) ERR-NOT-AUTHORIZED)
        (ok (map-set background-clearances
            teacher
            {
                clearance-type: clearance-type,
                clearance-status: clearance-status,
                issued-by: tx-sender,
                issue-date: issue-date,
                expiry-date: expiry-date,
                active: true
            }
        ))
    )
)

;; Update clearance status
(define-public (update-clearance-status
    (teacher principal)
    (clearance-status (string-ascii 20)))
    (begin
        (asserts! (is-authorized-verifier tx-sender) ERR-NOT-AUTHORIZED)
        (match (map-get? background-clearances teacher)
            clearance (ok (map-set background-clearances
                teacher
                (merge clearance {clearance-status: clearance-status})
            ))
            ERR-NOT-FOUND
        )
    )
)

;; read only functions
;;

;; Check if a principal is an authorized verifier
(define-read-only (is-authorized-verifier (verifier principal))
    (match (map-get? authorized-verifiers verifier)
        verifier-data (get active verifier-data)
        false
    )
)

;; Get teacher credential information
(define-read-only (get-credential (teacher principal))
    (ok (map-get? teacher-credentials teacher))
)

;; Get teacher endorsement for a specific subject
(define-read-only (get-endorsement (teacher principal) (subject (string-ascii 50)))
    (ok (map-get? teacher-endorsements {teacher: teacher, subject: subject}))
)

;; Get background clearance information
(define-read-only (get-clearance (teacher principal))
    (ok (map-get? background-clearances teacher))
)

;; Verify if a teacher has valid (non-expired, active) credentials
(define-read-only (verify-credential (teacher principal) (current-block-height uint))
    (match (map-get? teacher-credentials teacher)
        credential
            (ok {
                valid: (and
                    (get active credential)
                    (> (get expiry-date credential) current-block-height)
                ),
                credential: (some credential)
            })
        (ok {valid: false, credential: none})
    )
)

;; Verify if a teacher has valid endorsement for a subject
(define-read-only (verify-endorsement
    (teacher principal)
    (subject (string-ascii 50))
    (current-block-height uint))
    (match (map-get? teacher-endorsements {teacher: teacher, subject: subject})
        endorsement
            (ok {
                valid: (and
                    (get active endorsement)
                    (> (get expiry-date endorsement) current-block-height)
                ),
                endorsement: (some endorsement)
            })
        (ok {valid: false, endorsement: none})
    )
)

;; Verify if a teacher has valid background clearance
(define-read-only (verify-clearance (teacher principal) (current-block-height uint))
    (match (map-get? background-clearances teacher)
        clearance
            (ok {
                valid: (and
                    (and (get active clearance) (is-eq (get clearance-status clearance) "Clear"))
                    (> (get expiry-date clearance) current-block-height)
                ),
                clearance: (some clearance)
            })
        (ok {valid: false, clearance: none})
    )
)

;; Get verifier information
(define-read-only (get-verifier-info (verifier principal))
    (ok (map-get? authorized-verifiers verifier))
)

;; private functions
;;
