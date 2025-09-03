(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-listing-not-found (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant err-not-for-sale (err u106))
(define-constant err-invalid-price (err u107))
(define-constant err-breeding-failed (err u108))
(define-constant err-same-gender (err u109))
(define-constant err-too-young (err u110))
(define-constant err-invalid-input (err u111))
(define-constant err-batch-size-exceeded (err u112))

(define-data-var token-id-nonce uint u1)
(define-data-var contract-paused bool false)

(define-map tokens
    uint
    {
        owner: principal,
        animal-type: (string-ascii 20),
        breed: (string-ascii 30),
        gender: (string-ascii 6),
        birth-block: uint,
        health-status: (string-ascii 20),
        weight: uint,
        parents: (optional {
            mother: uint,
            father: uint,
        }),
        breeding-count: uint,
        last-bred-block: uint,
    }
)

(define-map token-listings
    uint
    {
        seller: principal,
        price: uint,
        listed-at-block: uint,
    }
)

(define-map breeding-registry
    {
        mother: uint,
        father: uint,
    }
    {
        offspring: uint,
        bred-at-block: uint,
    }
)

(define-map user-tokens
    principal
    (list 200 uint)
)
(define-map token-approvals
    uint
    principal
)

(define-public (mint-livestock
        (recipient principal)
        (animal-type (string-ascii 20))
        (breed (string-ascii 30))
        (gender (string-ascii 6))
        (weight uint)
    )
    (let ((new-token-id (var-get token-id-nonce)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> weight u0) err-invalid-input)
        (asserts! (or (is-eq gender "male") (is-eq gender "female"))
            err-invalid-input
        )
        (try! (nft-mint? livestock-token new-token-id recipient))
        (map-set tokens new-token-id {
            owner: recipient,
            animal-type: animal-type,
            breed: breed,
            gender: gender,
            birth-block: stacks-block-height,
            health-status: "healthy",
            weight: weight,
            parents: none,
            breeding-count: u0,
            last-bred-block: u0,
        })
        (var-set token-id-nonce (+ new-token-id u1))
        (try! (update-user-tokens recipient new-token-id true))
        (ok new-token-id)
    )
)

(define-public (transfer-token
        (token-id uint)
        (sender principal)
        (recipient principal)
    )
    (let ((token-data (unwrap! (map-get? tokens token-id) err-token-not-found)))
        (asserts! (is-eq (get owner token-data) sender) err-not-token-owner)
        (asserts! (is-eq tx-sender sender) err-not-token-owner)
        (try! (nft-transfer? livestock-token token-id sender recipient))
        (map-set tokens token-id (merge token-data { owner: recipient }))
        (try! (update-user-tokens sender token-id false))
        (try! (update-user-tokens recipient token-id true))
        (map-delete token-listings token-id)
        (ok true)
    )
)

(define-public (list-for-sale
        (token-id uint)
        (price uint)
    )
    (let ((token-data (unwrap! (map-get? tokens token-id) err-token-not-found)))
        (asserts! (is-eq (get owner token-data) tx-sender) err-not-token-owner)
        (asserts! (> price u0) err-invalid-price)
        (map-set token-listings token-id {
            seller: tx-sender,
            price: price,
            listed-at-block: stacks-block-height,
        })
        (ok true)
    )
)

(define-public (unlist-from-sale (token-id uint))
    (let ((token-data (unwrap! (map-get? tokens token-id) err-token-not-found)))
        (asserts! (is-eq (get owner token-data) tx-sender) err-not-token-owner)
        (map-delete token-listings token-id)
        (ok true)
    )
)

(define-public (buy-livestock (token-id uint))
    (let (
            (listing (unwrap! (map-get? token-listings token-id) err-listing-not-found))
            (token-data (unwrap! (map-get? tokens token-id) err-token-not-found))
        )
        (let (
                (price (get price listing))
                (seller (get seller listing))
            )
            (try! (stx-transfer? price tx-sender seller))
            (try! (transfer-token token-id seller tx-sender))
            (map-delete token-listings token-id)
            (ok true)
        )
    )
)

(define-public (breed-livestock
        (mother-id uint)
        (father-id uint)
    )
    (let (
            (mother-data (unwrap! (map-get? tokens mother-id) err-token-not-found))
            (father-data (unwrap! (map-get? tokens father-id) err-token-not-found))
        )
        (asserts! (is-eq (get owner mother-data) tx-sender) err-not-token-owner)
        (asserts! (is-eq (get owner father-data) tx-sender) err-not-token-owner)
        (asserts! (not (is-eq (get gender mother-data) (get gender father-data)))
            err-same-gender
        )
        (asserts! (is-eq (get gender mother-data) "female") err-breeding-failed)
        (asserts!
            (> stacks-block-height (+ (get birth-block mother-data) u52560))
            err-too-young
        )
        (asserts!
            (> stacks-block-height (+ (get birth-block father-data) u52560))
            err-too-young
        )
        (asserts!
            (> stacks-block-height (+ (get last-bred-block mother-data) u26280))
            err-breeding-failed
        )

        (let (
                (new-token-id (var-get token-id-nonce))
                (offspring-gender (if (is-eq (mod stacks-block-height u2) u0)
                    "male"
                    "female"
                ))
            )
            (try! (nft-mint? livestock-token new-token-id tx-sender))
            (map-set tokens new-token-id {
                owner: tx-sender,
                animal-type: (get animal-type mother-data),
                breed: (get breed mother-data),
                gender: offspring-gender,
                birth-block: stacks-block-height,
                health-status: "healthy",
                weight: u50,
                parents: (some {
                    mother: mother-id,
                    father: father-id,
                }),
                breeding-count: u0,
                last-bred-block: u0,
            })

            (map-set tokens mother-id
                (merge mother-data {
                    breeding-count: (+ (get breeding-count mother-data) u1),
                    last-bred-block: stacks-block-height,
                })
            )

            (map-set tokens father-id
                (merge father-data { breeding-count: (+ (get breeding-count father-data) u1) })
            )

            (map-set breeding-registry {
                mother: mother-id,
                father: father-id,
            } {
                offspring: new-token-id,
                bred-at-block: stacks-block-height,
            })

            (var-set token-id-nonce (+ new-token-id u1))
            (try! (update-user-tokens tx-sender new-token-id true))
            (ok new-token-id)
        )
    )
)

(define-public (update-health-status
        (token-id uint)
        (new-status (string-ascii 20))
    )
    (let ((token-data (unwrap! (map-get? tokens token-id) err-token-not-found)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set tokens token-id (merge token-data { health-status: new-status }))
        (ok true)
    )
)

(define-public (update-weight
        (token-id uint)
        (new-weight uint)
    )
    (let ((token-data (unwrap! (map-get? tokens token-id) err-token-not-found)))
        (asserts! (is-eq (get owner token-data) tx-sender) err-not-token-owner)
        (asserts! (> new-weight u0) err-invalid-input)
        (map-set tokens token-id (merge token-data { weight: new-weight }))
        (ok true)
    )
)

(define-public (set-contract-pause (paused bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set contract-paused paused)
        (ok true)
    )
)

(define-private (update-user-tokens
        (user principal)
        (token-id uint)
        (add bool)
    )
    (let ((current-tokens (default-to (list) (map-get? user-tokens user))))
        (if add
            (begin
                (map-set user-tokens user
                    (unwrap! (as-max-len? (append current-tokens token-id) u200)
                        err-invalid-input
                    ))
                (ok true)
            )
            (begin
                (map-set user-tokens user
                    (get result (filter-out-token current-tokens token-id))
                )
                (ok true)
            )
        )
    )
)

(define-private (filter-out-token
        (token-list (list 200 uint))
        (target-id uint)
    )
    (fold keep-if-not-match token-list {
        target: target-id,
        result: (list),
    })
)

(define-private (keep-if-not-match
        (token-id uint)
        (acc {
            target: uint,
            result: (list 200 uint),
        })
    )
    (if (not (is-eq token-id (get target acc)))
        {
            target: (get target acc),
            result: (unwrap-panic (as-max-len? (append (get result acc) token-id) u200)),
        }
        acc
    )
)

(define-read-only (get-token-info (token-id uint))
    (map-get? tokens token-id)
)

(define-read-only (get-listing-info (token-id uint))
    (map-get? token-listings token-id)
)

(define-read-only (get-user-tokens (user principal))
    (default-to (list) (map-get? user-tokens user))
)

(define-read-only (get-token-owner (token-id uint))
    (match (map-get? tokens token-id)
        token-data (some (get owner token-data))
        none
    )
)

(define-read-only (get-breeding-info
        (mother-id uint)
        (father-id uint)
    )
    (map-get? breeding-registry {
        mother: mother-id,
        father: father-id,
    })
)

(define-read-only (is-contract-paused)
    (var-get contract-paused)
)

(define-read-only (get-next-token-id)
    (var-get token-id-nonce)
)

(define-read-only (get-token-age-blocks (token-id uint))
    (match (map-get? tokens token-id)
        token-data (some (- stacks-block-height (get birth-block token-data)))
        none
    )
)

(define-read-only (can-breed
        (mother-id uint)
        (father-id uint)
    )
    (match (map-get? tokens mother-id)
        mother-data (match (map-get? tokens father-id)
            father-data (and
                (not (is-eq (get gender mother-data) (get gender father-data)))
                (is-eq (get gender mother-data) "female")
                (> stacks-block-height (+ (get birth-block mother-data) u52560))
                (> stacks-block-height (+ (get birth-block father-data) u52560))
                (> stacks-block-height
                    (+ (get last-bred-block mother-data) u26280)
                )
            )
            false
        )
        false
    )
)

(define-read-only (get-contract-stats)
    {
        total-tokens: (- (var-get token-id-nonce) u1),
        is-paused: (var-get contract-paused),
        current-block: stacks-block-height,
    }
)

(define-non-fungible-token livestock-token uint)

(define-read-only (get-last-token-id)
    (- (var-get token-id-nonce) u1)
)

(define-read-only (get-token-uri (token-id uint))
    (ok none)
)

(define-public (batch-mint-livestock (animal-data (list
    5
    {
        recipient: principal,
        animal-type: (string-ascii 20),
        breed: (string-ascii 30),
        gender: (string-ascii 6),
        weight: uint,
    }
)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= (len animal-data) u5) err-batch-size-exceeded)
        (asserts! (> (len animal-data) u0) err-invalid-input)
        (ok (fold mint-single animal-data (list)))
    )
)

(define-public (batch-list-for-sale (listing-data (list 5 {
    token-id: uint,
    price: uint,
})))
    (begin
        (asserts! (<= (len listing-data) u5) err-batch-size-exceeded)
        (asserts! (> (len listing-data) u0) err-invalid-input)
        (ok (fold list-single listing-data (list)))
    )
)

(define-private (mint-single
        (data {
            recipient: principal,
            animal-type: (string-ascii 20),
            breed: (string-ascii 30),
            gender: (string-ascii 6),
            weight: uint,
        })
        (acc (list 5 uint))
    )
    (match (mint-livestock (get recipient data) (get animal-type data) (get breed data)
        (get gender data) (get weight data)
    )
        token-id (unwrap-panic (as-max-len? (append acc token-id) u5))
        error-code
        acc
    )
)

(define-private (list-single
        (data {
            token-id: uint,
            price: uint,
        })
        (acc (list 5 bool))
    )
    (match (list-for-sale (get token-id data) (get price data))
        success (unwrap-panic (as-max-len? (append acc success) u5))
        error-code
        acc
    )
)
