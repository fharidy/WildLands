;; WildLands
;; An eco-adventure and conservation smart contract with nature-based rewards

(define-non-fungible-token expedition-badge uint)
(define-non-fungible-token nature-essence uint)

(define-map expeditions 
    { expedition-id: uint } 
    { 
        adventure-name: (string-ascii 50),
        departure-time: uint,
        max-explorers: uint,
        current-explorers: uint,
        conservation-credits: uint,
        biome-tags: (list 10 (string-ascii 20))
    }
)

(define-map explorer-badges 
    { explorer: principal } 
    { badges: (list 100 uint) }
)

(define-map explorer-conservation
    { explorer: principal }
    { 
        total-credits: uint,
        donated-credits: uint,
        biome-affinities: (list 10 uint)
    }
)

(define-map expedition-explorers
    { expedition-id: uint }
    { explorers: (list 1000 principal) }
)

(define-map biome-coalitions
    { biome-tag: (string-ascii 20) }
    { conservation-multiplier: uint }
)

(define-data-var badge-counter uint u0)
(define-data-var expedition-counter uint u0)

;; Error constants
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-EXPEDITION-CLOSED (err u101))
(define-constant ERR-ALREADY-JOINED (err u102))
(define-constant ERR-INSUFFICIENT-CREDITS (err u103))
(define-constant ERR-CREDIT-GRANT-FAILED (err u104))
(define-constant ERR-INVALID-EXPEDITION-PARAMS (err u105))
(define-constant ERR-BIOME-NOT-RECOGNIZED (err u106))
(define-constant ERR-INVALID-BIOME-TAG (err u107))

;; Validation Constants
(define-constant MAX-ADVENTURE-NAME-LENGTH u50)
(define-constant MAX-EXPLORERS u1000)
(define-constant MAX-CONSERVATION-CREDITS u10000)
(define-constant MAX-BIOME-TAGS u10)
(define-constant MAX-CONSERVATION-MULTIPLIER u5)
(define-constant MAX-BIOME-TAG-LENGTH u20)

;; Administrative Functions

(define-public (establish-biome-coalition 
    (biome-tag (string-ascii 20)) 
    (multiplier uint)
)
    (begin
        ;; Validate biome-tag
        (asserts! 
            (and 
                (> (len biome-tag) u0)
                (<= (len biome-tag) MAX-BIOME-TAG-LENGTH)
            ) 
            ERR-INVALID-BIOME-TAG
        )

        ;; Validate multiplier
        (asserts! 
            (and 
                (> multiplier u0)
                (<= multiplier MAX-CONSERVATION-MULTIPLIER)
            ) 
            ERR-INVALID-EXPEDITION-PARAMS
        )

        (try! (verify-ranger-authority))
        (map-set biome-coalitions 
            { biome-tag: biome-tag }
            { conservation-multiplier: multiplier }
        )
        (ok biome-tag)
    )
)

(define-public (launch-expedition 
    (adventure-name (string-ascii 50)) 
    (departure-time uint) 
    (max-explorers uint) 
    (conservation-credits uint)
    (biome-tags (list 10 (string-ascii 20)))
)
    ;; Input validation
    (begin
        ;; Validate adventure name length
        (asserts! 
            (and 
                (> (len adventure-name) u0)
                (<= (len adventure-name) MAX-ADVENTURE-NAME-LENGTH)
            ) 
            ERR-INVALID-EXPEDITION-PARAMS
        )

        ;; Validate biome tags
        (asserts! 
            (<= (len biome-tags) MAX-BIOME-TAGS) 
            ERR-INVALID-EXPEDITION-PARAMS
        )

        ;; Validate departure time (ensure it's a future time)
        (asserts! (> departure-time stacks-block-height) ERR-INVALID-EXPEDITION-PARAMS)

        ;; Validate max explorers
        (asserts! 
            (and 
                (> max-explorers u0)
                (<= max-explorers MAX-EXPLORERS)
            ) 
            ERR-INVALID-EXPEDITION-PARAMS
        )

        ;; Validate conservation credits
        (asserts! 
            (and 
                (> conservation-credits u0)
                (<= conservation-credits MAX-CONSERVATION-CREDITS)
            ) 
            ERR-INVALID-EXPEDITION-PARAMS
        )

        ;; Proceed with expedition launch
        (let
            ((expedition-id (+ (var-get expedition-counter) u1)))
            (try! (verify-ranger-authority))
            (map-set expeditions 
                { expedition-id: expedition-id }
                {
                    adventure-name: adventure-name,
                    departure-time: departure-time,
                    max-explorers: max-explorers,
                    current-explorers: u0,
                    conservation-credits: conservation-credits,
                    biome-tags: biome-tags
                }
            )
            (var-set expedition-counter expedition-id)
            (ok expedition-id)
        )
    )
)

(define-public (join-expedition (expedition-id uint))
    (let
        ((expedition (unwrap! (map-get? expeditions { expedition-id: expedition-id }) (err u404)))
         (current-count (get current-explorers expedition))
         (max-count (get max-explorers expedition)))
        
        ;; Check if expedition is full
        (asserts! (< current-count max-count) ERR-EXPEDITION-CLOSED)
        
        ;; Check if explorer has already joined
        (asserts! (has-not-joined tx-sender expedition-id) ERR-ALREADY-JOINED)
        
        ;; Mint badge and calculate biome conservation credits
        (let
            ((badge-id (+ (var-get badge-counter) u1))
             (credits-result (calculate-biome-conservation 
                 tx-sender 
                 (get conservation-credits expedition) 
                 (get biome-tags expedition)
             )))
            
            ;; Ensure credits were granted successfully
            (unwrap! credits-result ERR-CREDIT-GRANT-FAILED)
            
            ;; Update badge counter
            (var-set badge-counter badge-id)
            
            ;; Mint NFT badge
            (try! (nft-mint? expedition-badge badge-id tx-sender))
            
            ;; Update explorer badges
            (map-set explorer-badges
                { explorer: tx-sender }
                { badges: (append-badge (default-to (list ) (get badges (map-get? explorer-badges { explorer: tx-sender }))) badge-id) }
            )
            
            ;; Update expedition explorers
            (map-set expeditions 
                { expedition-id: expedition-id }
                (merge expedition { current-explorers: (+ current-count u1) })
            )
            
            (ok badge-id)
        )
    )
)

(define-public (donate-conservation-credits (credits uint))
    (let
        ((explorer-info (unwrap! (map-get? explorer-conservation { explorer: tx-sender }) (err u404)))
         (available-credits (- (get total-credits explorer-info) (get donated-credits explorer-info))))
        
        ;; Check if explorer has enough credits
        (asserts! (>= available-credits credits) ERR-INSUFFICIENT-CREDITS)
        
        ;; Update donated credits
        (map-set explorer-conservation
            { explorer: tx-sender }
            { 
                total-credits: (get total-credits explorer-info),
                donated-credits: (+ (get donated-credits explorer-info) credits),
                biome-affinities: (get biome-affinities explorer-info)
            }
        )
        
        (ok credits)
    )
)

;; Helper Functions

(define-private (verify-ranger-authority)
    (ok (asserts! (is-eq tx-sender contract-caller) ERR-UNAUTHORIZED-ACCESS))
)

(define-private (has-not-joined (explorer principal) (expedition-id uint))
    (is-none (index-of 
        (default-to (list ) 
            (get explorers (map-get? expedition-explorers { expedition-id: expedition-id }))
        )
        explorer
    ))
)

(define-private (append-badge (badges (list 100 uint)) (badge-id uint))
    (unwrap! (as-max-len? (append badges badge-id) u100) badges)
)

(define-private (calculate-biome-conservation 
    (explorer principal) 
    (base-credits uint)
    (expedition-biomes (list 10 (string-ascii 20)))
)
    (let
        ((current-conservation (default-to 
            { 
                total-credits: u0, 
                donated-credits: u0, 
                biome-affinities: (list ) 
            } 
            (map-get? explorer-conservation { explorer: explorer })))
         (biome-bonus (calculate-biome-bonus expedition-biomes)))
        
        (map-set explorer-conservation
            { explorer: explorer }
            {
                total-credits: (+ 
                    (get total-credits current-conservation) 
                    (* base-credits (+ u1 biome-bonus))
                ),
                donated-credits: (get donated-credits current-conservation),
                biome-affinities: (append-affinity 
                    (get biome-affinities current-conservation) 
                    biome-bonus
                )
            }
        )
        (ok base-credits)
    )
)

(define-private (calculate-biome-bonus (biomes (list 10 (string-ascii 20))))
    (fold 
        + 
        (map get-biome-multiplier biomes)
        u0
    )
)

(define-private (get-biome-multiplier (biome-tag (string-ascii 20)))
    (default-to u0 
        (get conservation-multiplier 
            (map-get? biome-coalitions { biome-tag: biome-tag })
        )
    )
)

(define-private (append-affinity 
    (affinities (list 10 uint)) 
    (multiplier uint)
)
    (unwrap! 
        (as-max-len? 
            (if (is-none (index-of affinities multiplier))
                (append affinities multiplier)
                affinities
            ) 
            u10
        ) 
        affinities
    )
)

;; Read-Only Functions

(define-read-only (get-explorer-badges (explorer principal))
    (map-get? explorer-badges { explorer: explorer })
)

(define-read-only (get-explorer-conservation (explorer principal))
    (map-get? explorer-conservation { explorer: explorer })
)

(define-read-only (get-expedition-details (expedition-id uint))
    (map-get? expeditions { expedition-id: expedition-id })
)

(define-read-only (get-biome-coalition (biome-tag (string-ascii 20)))
    (map-get? biome-coalitions { biome-tag: biome-tag })
)