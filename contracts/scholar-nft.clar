;; ScholarNFT - Decentralized Education Sponsorship Platform
;; A comprehensive smart contract for managing scholarship NFTs and applications

;; ==============================================
;; CONSTANTS AND ERROR CODES
;; ==============================================

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-TOKEN-ID (err u101))
(define-constant ERR-SCHOLARSHIP-NOT-FOUND (err u102))
(define-constant ERR-APPLICATION-NOT-FOUND (err u103))
(define-constant ERR-INSUFFICIENT-FUNDS (err u104))
(define-constant ERR-DEADLINE-PASSED (err u105))
(define-constant ERR-ALREADY-APPLIED (err u106))
(define-constant ERR-APPLICATION-NOT-APPROVED (err u107))
(define-constant ERR-SCHOLARSHIP-INACTIVE (err u108))
(define-constant ERR-INVALID-AMOUNT (err u109))
(define-constant ERR-ALREADY-CLAIMED (err u110))

;; ==============================================
;; DATA VARIABLES
;; ==============================================

(define-data-var last-token-id uint u0)
(define-data-var last-scholarship-id uint u0)
(define-data-var last-application-id uint u0)
(define-data-var contract-uri (optional (string-utf8 256)) none)

;; ==============================================
;; DATA MAPS
;; ==============================================

;; NFT token data
(define-map token-count principal uint)
(define-map market-listings uint {price: uint, seller: principal})

;; Scholarship data structure
(define-map scholarships uint {
    id: uint,
    sponsor: principal,
    title: (string-utf8 100),
    description: (string-utf8 500),
    amount: uint,
    field-of-study: (string-utf8 50),
    min-gpa: uint,
    application-deadline: uint,
    selection-deadline: uint,
    max-recipients: uint,
    current-recipients: uint,
    is-active: bool,
    created-at: uint,
    metadata-uri: (optional (string-utf8 256))
})

;; Application data structure
(define-map applications uint {
    id: uint,
    scholarship-id: uint,
    student: principal,
    personal-statement: (string-utf8 1000),
    gpa: uint,
    field-of-study: (string-utf8 50),
    documents-hash: (string-ascii 64),
    status: (string-ascii 20), ;; "pending", "approved", "rejected", "claimed"
    applied-at: uint,
    reviewed-at: (optional uint),
    reviewer-notes: (optional (string-utf8 500))
})

;; Track student applications to prevent duplicates
(define-map student-applications {student: principal, scholarship-id: uint} uint)

;; Track scholarship NFTs awarded to students
(define-map scholarship-awards uint {
    scholarship-id: uint,
    student: principal,
    token-id: uint,
    awarded-at: uint,
    amount: uint
})

;; Track tokens owned by users
(define-map token-owners uint principal)
(define-map owner-tokens {owner: principal, token-id: uint} bool)

;; ==============================================
;; SIP-009 NFT TRAIT IMPLEMENTATION
;; ==============================================

(define-non-fungible-token scholarship-nft uint)

(define-read-only (get-last-token-id)
    (ok (var-get last-token-id))
)

(define-read-only (get-token-uri (token-id uint))
    (match (map-get? scholarship-awards token-id)
        award (match (map-get? scholarships (get scholarship-id award))
                    scholarship (ok (get metadata-uri scholarship))
                    (ok none))
        (ok none)
    )
)

(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? scholarship-nft token-id))
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) ERR-NOT-AUTHORIZED)
        (nft-transfer? scholarship-nft token-id sender recipient)
    )
)

;; ==============================================
;; SCHOLARSHIP MANAGEMENT FUNCTIONS
;; ==============================================

(define-public (create-scholarship 
    (title (string-utf8 100))
    (description (string-utf8 500))
    (amount uint)
    (field-of-study (string-utf8 50))
    (min-gpa uint)
    (application-deadline uint)
    (selection-deadline uint)
    (max-recipients uint)
    (metadata-uri (optional (string-utf8 256))))
    (let ((scholarship-id (+ (var-get last-scholarship-id) u1)))
        (begin
            (asserts! (> amount u0) ERR-INVALID-AMOUNT)
            (asserts! (> application-deadline stacks-block-height) ERR-DEADLINE-PASSED)
            (asserts! (> selection-deadline application-deadline) ERR-DEADLINE-PASSED)
            (asserts! (> max-recipients u0) ERR-INVALID-AMOUNT)
            
            (map-set scholarships scholarship-id {
                id: scholarship-id,
                sponsor: tx-sender,
                title: title,
                description: description,
                amount: amount,
                field-of-study: field-of-study,
                min-gpa: min-gpa,
                application-deadline: application-deadline,
                selection-deadline: selection-deadline,
                max-recipients: max-recipients,
                current-recipients: u0,
                is-active: true,
                created-at: stacks-block-height,
                metadata-uri: metadata-uri
            })
            
            (var-set last-scholarship-id scholarship-id)
            (ok scholarship-id)
        )
    )
)

(define-public (update-scholarship-status (scholarship-id uint) (is-active bool))
    (match (map-get? scholarships scholarship-id)
        scholarship (begin
                        (asserts! (is-eq tx-sender (get sponsor scholarship)) ERR-NOT-AUTHORIZED)
                        (map-set scholarships scholarship-id 
                            (merge scholarship {is-active: is-active}))
                        (ok true))
        ERR-SCHOLARSHIP-NOT-FOUND
    )
)

;; ==============================================
;; APPLICATION FUNCTIONS
;; ==============================================

(define-public (apply-for-scholarship
    (scholarship-id uint)
    (personal-statement (string-utf8 1000))
    (gpa uint)
    (field-of-study (string-utf8 50))
    (documents-hash (string-ascii 64)))
    (let ((application-id (+ (var-get last-application-id) u1))
          (application-key {student: tx-sender, scholarship-id: scholarship-id}))
        (match (map-get? scholarships scholarship-id)
            scholarship (begin
                            (asserts! (get is-active scholarship) ERR-SCHOLARSHIP-INACTIVE)
                            (asserts! (<= stacks-block-height (get application-deadline scholarship)) ERR-DEADLINE-PASSED)
                            (asserts! (>= gpa (get min-gpa scholarship)) ERR-INVALID-AMOUNT)
                            (asserts! (is-none (map-get? student-applications application-key)) ERR-ALREADY-APPLIED)
                            
                            (map-set applications application-id {
                                id: application-id,
                                scholarship-id: scholarship-id,
                                student: tx-sender,
                                personal-statement: personal-statement,
                                gpa: gpa,
                                field-of-study: field-of-study,
                                documents-hash: documents-hash,
                                status: "pending",
                                applied-at: stacks-block-height,
                                reviewed-at: none,
                                reviewer-notes: none
                            })
                            
                            (map-set student-applications application-key application-id)
                            (var-set last-application-id application-id)
                            (ok application-id))
            ERR-SCHOLARSHIP-NOT-FOUND
        )
    )
)

(define-public (review-application 
    (application-id uint)
    (approved bool)
    (reviewer-notes (optional (string-utf8 500))))
    (match (map-get? applications application-id)
        application (match (map-get? scholarships (get scholarship-id application))
                        scholarship (begin
                                        (asserts! (is-eq tx-sender (get sponsor scholarship)) ERR-NOT-AUTHORIZED)
                                        (asserts! (<= stacks-block-height (get selection-deadline scholarship)) ERR-DEADLINE-PASSED)
                                        (asserts! (is-eq (get status application) "pending") ERR-APPLICATION-NOT-FOUND)
                                        
                                        (let ((new-status (if approved "approved" "rejected")))
                                            (map-set applications application-id
                                                (merge application {
                                                    status: new-status,
                                                    reviewed-at: (some stacks-block-height),
                                                    reviewer-notes: reviewer-notes
                                                }))
                                            (ok approved)))
                        ERR-SCHOLARSHIP-NOT-FOUND)
        ERR-APPLICATION-NOT-FOUND
    )
)

;; ==============================================
;; NFT CLAIMING AND AWARD FUNCTIONS
;; ==============================================

(define-public (claim-scholarship (application-id uint))
    (match (map-get? applications application-id)
        application (match (map-get? scholarships (get scholarship-id application))
                        scholarship (begin
                                        (asserts! (is-eq tx-sender (get student application)) ERR-NOT-AUTHORIZED)
                                        (asserts! (is-eq (get status application) "approved") ERR-APPLICATION-NOT-APPROVED)
                                        (asserts! (< (get current-recipients scholarship) (get max-recipients scholarship)) ERR-INSUFFICIENT-FUNDS)
                                        
                                        (let ((token-id (+ (var-get last-token-id) u1))
                                              (award-amount (get amount scholarship)))
                                            
                                            ;; Mint NFT to student
                                            (try! (nft-mint? scholarship-nft token-id tx-sender))
                                            
                                            ;; Update application status
                                            (map-set applications application-id
                                                (merge application {status: "claimed"}))
                                            
                                            ;; Create scholarship award record
                                            (map-set scholarship-awards token-id {
                                                scholarship-id: (get scholarship-id application),
                                                student: tx-sender,
                                                token-id: token-id,
                                                awarded-at: stacks-block-height,
                                                amount: award-amount
                                            })
                                            
                                            ;; Update scholarship recipient count
                                            (map-set scholarships (get scholarship-id application)
                                                (merge scholarship {current-recipients: (+ (get current-recipients scholarship) u1)}))
                                            
                                            ;; Update token tracking
                                            (map-set token-owners token-id tx-sender)
                                            (map-set owner-tokens {owner: tx-sender, token-id: token-id} true)
                                            (var-set last-token-id token-id)
                                            
                                            ;; Transfer funds to student (in a real implementation, this would involve STX transfer)
                                            (ok token-id)))
                        ERR-SCHOLARSHIP-NOT-FOUND)
        ERR-APPLICATION-NOT-FOUND
    )
)

;; ==============================================
;; READ-ONLY FUNCTIONS
;; ==============================================

(define-read-only (get-scholarship-details (scholarship-id uint))
    (map-get? scholarships scholarship-id)
)

(define-read-only (get-application-details (application-id uint))
    (map-get? applications application-id)
)

(define-read-only (get-scholarship-award (token-id uint))
    (map-get? scholarship-awards token-id)
)

(define-read-only (get-student-application (student principal) (scholarship-id uint))
    (map-get? student-applications {student: student, scholarship-id: scholarship-id})
)

(define-read-only (get-total-scholarships)
    (var-get last-scholarship-id)
)

(define-read-only (get-total-applications)
    (var-get last-application-id)
)

(define-read-only (get-total-nfts)
    (var-get last-token-id)
)

(define-read-only (get-scholarship-recipients (scholarship-id uint))
    (match (map-get? scholarships scholarship-id)
        scholarship (ok (get current-recipients scholarship))
        ERR-SCHOLARSHIP-NOT-FOUND
    )
)

;; Check if a student has an active application for a scholarship
(define-read-only (has-active-application (student principal) (scholarship-id uint))
    (match (map-get? student-applications {student: student, scholarship-id: scholarship-id})
        application-id (match (map-get? applications application-id)
                           application (ok (not (is-eq (get status application) "rejected")))
                           (ok false))
        (ok false)
    )
)

;; Get all scholarship IDs (simplified version without interdependence)
(define-read-only (get-scholarship-ids-range (start uint) (limit uint))
    (let ((total (var-get last-scholarship-id))
          (end (min (+ start limit) total)))
        (if (<= start total)
            (ok {start: start, end: end, total: total})
            (ok {start: u0, end: u0, total: total})
        )
    )
)

;; Get contract statistics
(define-read-only (get-contract-stats)
    (ok {
        total-scholarships: (var-get last-scholarship-id),
        total-applications: (var-get last-application-id),
        total-nfts-minted: (var-get last-token-id),
        contract-owner: CONTRACT-OWNER
    })
)

;; Verify scholarship eligibility for a student
(define-read-only (check-eligibility (student principal) (scholarship-id uint) (gpa uint))
    (match (map-get? scholarships scholarship-id)
        scholarship (ok {
                        is-active: (get is-active scholarship),
                        deadline-valid: (<= stacks-block-height (get application-deadline scholarship)),
                        gpa-meets-requirement: (>= gpa (get min-gpa scholarship)),
                        not-already-applied: (is-none (map-get? student-applications {student: student, scholarship-id: scholarship-id})),
                        slots-available: (< (get current-recipients scholarship) (get max-recipients scholarship))
                    })
        ERR-SCHOLARSHIP-NOT-FOUND
    )
)

;; ==============================================
;; UTILITY FUNCTIONS
;; ==============================================

(define-private (min (a uint) (b uint))
    (if (< a b) a b)
)

;; ==============================================
;; CONTRACT INITIALIZATION
;; ==============================================

;; Initialize contract (this is called when the contract is deployed)
(begin
    (var-set contract-uri (some u"https://scholarnft.xyz/metadata/contract.json"))
)

;; title: scholar-nft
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

