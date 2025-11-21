;; title: provider-registry
;; summary: Registry of verified healthcare providers, licenses, and specialties.

(define-constant ERR_UNAUTHORIZED u100)
(define-constant ERR_PROVIDER_EXISTS u101)
(define-constant ERR_PROVIDER_UNKNOWN u102)

(define-data-var registry-admin principal tx-sender)
(define-data-var next-provider-id uint u1)

(define-map providers
  { id: uint }
  { owner: principal,
    npi: (string-ascii 32),
    name: (string-ascii 64),
    license-number: (string-ascii 32),
    license-state: (string-ascii 16),
    specialty: (string-ascii 32),
    active: bool })

(define-map provider-billing-codes
  { provider-id: uint, code-prefix: (string-ascii 8) }
  { enabled: bool })

(define-private (is-admin (who principal))
  (is-eq who (var-get registry-admin)))

(define-private (only-admin)
  (if (is-admin tx-sender)
      (ok true)
      (err ERR_UNAUTHORIZED)))

(define-public (set-admin (new-admin principal))
  (begin
    (try! (only-admin))
    (var-set registry-admin new-admin)
    (ok true)))

(define-public (register-provider
    (npi (string-ascii 32))
    (name (string-ascii 64))
    (license-number (string-ascii 32))
    (license-state (string-ascii 16))
    (specialty (string-ascii 32)))
  (let ((pid (var-get next-provider-id)))
    (if (is-some (map-get? providers { id: pid }))
        (err ERR_PROVIDER_EXISTS)
        (begin
          (map-set providers
            { id: pid }
            { owner: tx-sender,
              npi: npi,
              name: name,
              license-number: license-number,
              license-state: license-state,
              specialty: specialty,
              active: true })
          (var-set next-provider-id (+ pid u1))
          (ok pid)))))

(define-public (update-provider-profile
    (provider-id uint)
    (name (string-ascii 64))
    (specialty (string-ascii 32)))
  (match (map-get? providers { id: provider-id })
    provider
    (if (not (is-eq (get owner provider) tx-sender))
        (err ERR_UNAUTHORIZED)
        (begin
          (map-set providers
            { id: provider-id }
            { owner: (get owner provider),
              npi: (get npi provider),
              name: name,
              license-number: (get license-number provider),
              license-state: (get license-state provider),
              specialty: specialty,
              active: (get active provider) })
          (ok true)))
    (err ERR_PROVIDER_UNKNOWN)))

(define-public (set-provider-active
    (provider-id uint)
    (active bool))
  (begin
    (try! (only-admin))
    (match (map-get? providers { id: provider-id })
      provider
      (begin
        (map-set providers
          { id: provider-id }
          { owner: (get owner provider),
            npi: (get npi provider),
            name: (get name provider),
            license-number: (get license-number provider),
            license-state: (get license-state provider),
            specialty: (get specialty provider),
            active: active })
        (ok true))
      (err ERR_PROVIDER_UNKNOWN))))

(define-public (add-billing-code-prefix
    (provider-id uint)
    (code-prefix (string-ascii 8)))
  (match (map-get? providers { id: provider-id })
    provider
    (if (not (is-admin tx-sender))
        (err ERR_UNAUTHORIZED)
        (begin
          (map-set provider-billing-codes
            { provider-id: provider-id, code-prefix: code-prefix }
            { enabled: true })
          (ok true)))
    (err ERR_PROVIDER_UNKNOWN)))

(define-public (remove-billing-code-prefix
    (provider-id uint)
    (code-prefix (string-ascii 8)))
  (begin
    (try! (only-admin))
    (map-set provider-billing-codes
      { provider-id: provider-id, code-prefix: code-prefix }
      { enabled: false })
    (ok true)))

(define-read-only (get-provider (provider-id uint))
  (map-get? providers { id: provider-id }))

(define-read-only (is-provider-active (provider-id uint))
  (match (map-get? providers { id: provider-id })
    provider (get active provider)
    false))

(define-read-only (can-bill-code
    (provider-id uint)
    (code-prefix (string-ascii 8)))
  (match (map-get? provider-billing-codes
           { provider-id: provider-id, code-prefix: code-prefix })
    entry (get enabled entry)
    false))

