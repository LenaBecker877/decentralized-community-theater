;; Theater Production Coordinator
;; Manages community theater productions, talent coordination, and venue management

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-params (err u104))
(define-constant err-venue-unavailable (err u105))
(define-constant err-already-booked (err u106))
(define-constant err-production-not-active (err u107))
(define-constant err-invalid-date (err u108))

;; Data Variables
(define-data-var next-talent-id uint u1)
(define-data-var next-production-id uint u1)
(define-data-var next-venue-id uint u1)
(define-data-var next-rehearsal-id uint u1)
(define-data-var next-show-id uint u1)

;; Data Maps

;; Talent profiles
(define-map talent-profiles
    principal
    {
        talent-id: uint,
        name: (string-ascii 100),
        role-type: (string-ascii 50),
        skills: (string-ascii 200),
        experience: (string-ascii 500),
        available: bool,
        productions-count: uint,
        rating: uint,
        joined-at: uint
    }
)

;; Productions
(define-map productions
    uint
    {
        production-id: uint,
        title: (string-ascii 100),
        description: (string-ascii 500),
        director: principal,
        status: (string-ascii 20),
        start-date: uint,
        end-date: (optional uint),
        venue-id: (optional uint),
        cast-size: uint,
        created-at: uint
    }
)

;; Role assignments
(define-map role-assignments
    {production-id: uint, role: (string-ascii 50)}
    {
        talent: principal,
        assigned-at: uint,
        confirmed: bool
    }
)

;; Venues
(define-map venues
    uint
    {
        venue-id: uint,
        name: (string-ascii 100),
        location: (string-ascii 200),
        capacity: uint,
        technical-specs: (string-ascii 300),
        manager: principal,
        active: bool,
        total-bookings: uint
    }
)

;; Venue bookings
(define-map venue-bookings
    {venue-id: uint, date: uint}
    {
        production-id: uint,
        purpose: (string-ascii 100),
        booked-by: principal,
        booked-at: uint
    }
)

;; Rehearsals
(define-map rehearsals
    uint
    {
        rehearsal-id: uint,
        production-id: uint,
        date: uint,
        duration: uint,
        location: (string-ascii 200),
        notes: (string-ascii 500),
        attendance-required: uint,
        scheduled-by: principal
    }
)

;; Shows
(define-map shows
    uint
    {
        show-id: uint,
        production-id: uint,
        venue-id: uint,
        date: uint,
        time: (string-ascii 20),
        ticket-price: uint,
        tickets-available: uint,
        tickets-sold: uint,
        status: (string-ascii 20)
    }
)

;; Audience reviews
(define-map audience-reviews
    {show-id: uint, reviewer: principal}
    {
        rating: uint,
        review: (string-ascii 500),
        submitted-at: uint
    }
)

;; Talent experience records
(define-map talent-experience
    {talent: principal, production-id: uint}
    {
        role: (string-ascii 50),
        performance-rating: uint,
        notes: (string-ascii 300)
    }
)

;; Read-only functions

(define-read-only (get-talent (talent principal))
    (map-get? talent-profiles talent)
)

(define-read-only (get-production (production-id uint))
    (map-get? productions production-id)
)

(define-read-only (get-venue (venue-id uint))
    (map-get? venues venue-id)
)

(define-read-only (get-rehearsal (rehearsal-id uint))
    (map-get? rehearsals rehearsal-id)
)

(define-read-only (get-show (show-id uint))
    (map-get? shows show-id)
)

(define-read-only (get-role-assignment (production-id uint) (role (string-ascii 50)))
    (map-get? role-assignments {production-id: production-id, role: role})
)

(define-read-only (get-venue-booking (venue-id uint) (date uint))
    (map-get? venue-bookings {venue-id: venue-id, date: date})
)

(define-read-only (get-review (show-id uint) (reviewer principal))
    (map-get? audience-reviews {show-id: show-id, reviewer: reviewer})
)

(define-read-only (get-talent-experience (talent principal) (production-id uint))
    (map-get? talent-experience {talent: talent, production-id: production-id})
)

;; Public functions

;; Register as talent
(define-public (register-talent (name (string-ascii 100)) (role-type (string-ascii 50)) (skills (string-ascii 200)) (experience (string-ascii 500)))
    (let
        (
            (caller tx-sender)
            (new-id (var-get next-talent-id))
        )
        (asserts! (is-none (map-get? talent-profiles caller)) err-already-exists)
        (asserts! (> (len name) u0) err-invalid-params)
        (map-set talent-profiles caller {
            talent-id: new-id,
            name: name,
            role-type: role-type,
            skills: skills,
            experience: experience,
            available: true,
            productions-count: u0,
            rating: u5,
            joined-at: stacks-block-height
        })
        (var-set next-talent-id (+ new-id u1))
        (ok new-id)
    )
)

;; Create production
(define-public (create-production (title (string-ascii 100)) (description (string-ascii 500)) (start-date uint))
    (let
        (
            (production-id (var-get next-production-id))
            (caller tx-sender)
        )
        (asserts! (> (len title) u0) err-invalid-params)
        (asserts! (> start-date stacks-block-height) err-invalid-date)
        (map-set productions production-id {
            production-id: production-id,
            title: title,
            description: description,
            director: caller,
            status: "planning",
            start-date: start-date,
            end-date: none,
            venue-id: none,
            cast-size: u0,
            created-at: stacks-block-height
        })
        (var-set next-production-id (+ production-id u1))
        (ok production-id)
    )
)

;; Register venue
(define-public (register-venue (name (string-ascii 100)) (location (string-ascii 200)) (capacity uint) (technical-specs (string-ascii 300)))
    (let
        (
            (venue-id (var-get next-venue-id))
            (caller tx-sender)
        )
        (asserts! (> (len name) u0) err-invalid-params)
        (asserts! (> capacity u0) err-invalid-params)
        (map-set venues venue-id {
            venue-id: venue-id,
            name: name,
            location: location,
            capacity: capacity,
            technical-specs: technical-specs,
            manager: caller,
            active: true,
            total-bookings: u0
        })
        (var-set next-venue-id (+ venue-id u1))
        (ok venue-id)
    )
)

;; Assign role to talent
(define-public (assign-role (production-id uint) (role (string-ascii 50)) (talent principal))
    (let
        (
            (production-data (unwrap! (map-get? productions production-id) err-not-found))
            (talent-data (unwrap! (map-get? talent-profiles talent) err-not-found))
            (caller tx-sender)
        )
        (asserts! (is-eq caller (get director production-data)) err-unauthorized)
        (asserts! (get available talent-data) err-invalid-params)
        (asserts! (is-none (map-get? role-assignments {production-id: production-id, role: role})) err-already-exists)
        
        (map-set role-assignments
            {production-id: production-id, role: role}
            {
                talent: talent,
                assigned-at: stacks-block-height,
                confirmed: false
            }
        )
        
        (map-set productions production-id
            (merge production-data {cast-size: (+ (get cast-size production-data) u1)})
        )
        (ok true)
    )
)

;; Confirm role assignment
(define-public (confirm-role (production-id uint) (role (string-ascii 50)))
    (let
        (
            (assignment (unwrap! (map-get? role-assignments {production-id: production-id, role: role}) err-not-found))
            (caller tx-sender)
        )
        (asserts! (is-eq caller (get talent assignment)) err-unauthorized)
        (map-set role-assignments
            {production-id: production-id, role: role}
            (merge assignment {confirmed: true})
        )
        (ok true)
    )
)

;; Book venue
(define-public (book-venue (venue-id uint) (date uint) (production-id uint) (purpose (string-ascii 100)))
    (let
        (
            (venue-data (unwrap! (map-get? venues venue-id) err-not-found))
            (production-data (unwrap! (map-get? productions production-id) err-not-found))
            (caller tx-sender)
        )
        (asserts! (is-eq caller (get director production-data)) err-unauthorized)
        (asserts! (get active venue-data) err-venue-unavailable)
        (asserts! (is-none (map-get? venue-bookings {venue-id: venue-id, date: date})) err-already-booked)
        
        (map-set venue-bookings
            {venue-id: venue-id, date: date}
            {
                production-id: production-id,
                purpose: purpose,
                booked-by: caller,
                booked-at: stacks-block-height
            }
        )
        
        (map-set venues venue-id
            (merge venue-data {total-bookings: (+ (get total-bookings venue-data) u1)})
        )
        (ok true)
    )
)

;; Schedule rehearsal
(define-public (schedule-rehearsal (production-id uint) (date uint) (duration uint) (location (string-ascii 200)) (notes (string-ascii 500)) (attendance-required uint))
    (let
        (
            (rehearsal-id (var-get next-rehearsal-id))
            (production-data (unwrap! (map-get? productions production-id) err-not-found))
            (caller tx-sender)
        )
        (asserts! (is-eq caller (get director production-data)) err-unauthorized)
        (asserts! (> date stacks-block-height) err-invalid-date)
        
        (map-set rehearsals rehearsal-id {
            rehearsal-id: rehearsal-id,
            production-id: production-id,
            date: date,
            duration: duration,
            location: location,
            notes: notes,
            attendance-required: attendance-required,
            scheduled-by: caller
        })
        
        (var-set next-rehearsal-id (+ rehearsal-id u1))
        (ok rehearsal-id)
    )
)

;; Schedule show
(define-public (schedule-show (production-id uint) (venue-id uint) (date uint) (time (string-ascii 20)) (ticket-price uint) (tickets-available uint))
    (let
        (
            (show-id (var-get next-show-id))
            (production-data (unwrap! (map-get? productions production-id) err-not-found))
            (venue-data (unwrap! (map-get? venues venue-id) err-not-found))
            (caller tx-sender)
        )
        (asserts! (is-eq caller (get director production-data)) err-unauthorized)
        (asserts! (get active venue-data) err-venue-unavailable)
        (asserts! (> date stacks-block-height) err-invalid-date)
        
        (map-set shows show-id {
            show-id: show-id,
            production-id: production-id,
            venue-id: venue-id,
            date: date,
            time: time,
            ticket-price: ticket-price,
            tickets-available: tickets-available,
            tickets-sold: u0,
            status: "scheduled"
        })
        
        (var-set next-show-id (+ show-id u1))
        (ok show-id)
    )
)

;; Submit audience review
(define-public (submit-review (show-id uint) (rating uint) (review (string-ascii 500)))
    (let
        (
            (show-data (unwrap! (map-get? shows show-id) err-not-found))
            (caller tx-sender)
        )
        (asserts! (<= rating u10) err-invalid-params)
        (asserts! (is-eq (get status show-data) "completed") err-invalid-params)
        
        (map-set audience-reviews
            {show-id: show-id, reviewer: caller}
            {
                rating: rating,
                review: review,
                submitted-at: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Record talent experience
(define-public (add-talent-experience (talent principal) (production-id uint) (role (string-ascii 50)) (performance-rating uint) (notes (string-ascii 300)))
    (let
        (
            (production-data (unwrap! (map-get? productions production-id) err-not-found))
            (talent-data (unwrap! (map-get? talent-profiles talent) err-not-found))
            (caller tx-sender)
        )
        (asserts! (is-eq caller (get director production-data)) err-unauthorized)
        (asserts! (<= performance-rating u10) err-invalid-params)
        
        (map-set talent-experience
            {talent: talent, production-id: production-id}
            {
                role: role,
                performance-rating: performance-rating,
                notes: notes
            }
        )
        
        (map-set talent-profiles talent
            (merge talent-data {productions-count: (+ (get productions-count talent-data) u1)})
        )
        (ok true)
    )
)

;; Update production status
(define-public (update-production-status (production-id uint) (new-status (string-ascii 20)))
    (let
        (
            (production-data (unwrap! (map-get? productions production-id) err-not-found))
            (caller tx-sender)
        )
        (asserts! (is-eq caller (get director production-data)) err-unauthorized)
        (map-set productions production-id
            (merge production-data {status: new-status})
        )
        (ok true)
    )
)

;; Update talent availability
(define-public (update-availability (available bool))
    (let
        (
            (caller tx-sender)
            (talent-data (unwrap! (map-get? talent-profiles caller) err-not-found))
        )
        (map-set talent-profiles caller
            (merge talent-data {available: available})
        )
        (ok true)
    )
)

;; Update show status
(define-public (update-show-status (show-id uint) (new-status (string-ascii 20)))
    (let
        (
            (show-data (unwrap! (map-get? shows show-id) err-not-found))
            (production-data (unwrap! (map-get? productions (get production-id show-data)) err-not-found))
            (caller tx-sender)
        )
        (asserts! (is-eq caller (get director production-data)) err-unauthorized)
        (map-set shows show-id
            (merge show-data {status: new-status})
        )
        (ok true)
    )
)

;; Sell tickets
(define-public (sell-tickets (show-id uint) (quantity uint))
    (let
        (
            (show-data (unwrap! (map-get? shows show-id) err-not-found))
        )
        (asserts! (is-eq (get status show-data) "scheduled") err-invalid-params)
        (asserts! (<= (+ (get tickets-sold show-data) quantity) (get tickets-available show-data)) err-invalid-params)
        
        (map-set shows show-id
            (merge show-data {tickets-sold: (+ (get tickets-sold show-data) quantity)})
        )
        (ok true)
    )
)

