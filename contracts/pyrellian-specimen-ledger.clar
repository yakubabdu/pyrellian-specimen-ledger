;; Pyrellian Specimen Ledger System
;; Supports collaborative research initiatives through granular permission structures and data integrity protocols

;; ===============================
;; SYSTEM CONFIGURATION CONSTANTS  
;; ===============================

;; Administrative Authority Definition
(define-constant ARCHIVE_ADMINISTRATOR tx-sender)

;; Protocol Error Code Classifications
(define-constant ERROR_INVALID_PERMISSIONS (err u705))
(define-constant ERROR_SPECIMEN_NOT_FOUND (err u701))
(define-constant ERROR_UNAUTHORIZED_ACCESS (err u700))
(define-constant ERROR_DUPLICATE_REGISTRATION (err u702))
(define-constant ERROR_INVALID_MEASUREMENT_DATA (err u704))
(define-constant ERROR_NOMENCLATURE_VIOLATION (err u703))

;; ===============================
;; ARCHIVE SEQUENCE MANAGEMENT
;; ===============================

;; Global specimen registration counter
(define-data-var specimen-counter uint u0)

;; ===============================
;; PRIMARY DATA STORAGE STRUCTURES
;; ===============================

;; Core botanical specimen archive repository
(define-map zephyrian-flora-archive
  { specimen-uuid: uint }
  {
    botanical-designation: (string-ascii 80),
    specimen-curator: principal,
    dimensional-measurement: uint,
    registration-epoch: uint,
    scientific-description: (string-ascii 256),
    genetic-identifiers: (list 8 (string-ascii 40))
  }
)

;; Research collaboration access control matrix
(define-map curator-access-permissions
  { specimen-uuid: uint, research-partner: principal }
  { archive-access-granted: bool }
)

;; ===============================
;; INTERNAL VALIDATION UTILITIES
;; ===============================

;; Verifies genetic marker conformity to international standards
(define-private (validate-genetic-markers (marker-set (list 8 (string-ascii 40))))
  (and
    (> (len marker-set) u0)
    (<= (len marker-set) u8)
    (is-eq (len (filter validate-single-marker marker-set)) (len marker-set))
  )
)

;; Individual genetic marker validation function
(define-private (validate-single-marker (genetic-marker (string-ascii 40)))
  (and 
    (> (len genetic-marker) u0)
    (< (len genetic-marker) u41)
  )
)

;; Archive existence verification utility
(define-private (specimen-record-exists (specimen-uuid uint))
  (is-some (map-get? zephyrian-flora-archive { specimen-uuid: specimen-uuid }))
)

;; Curator authorization verification function
(define-private (verify-curator-authority (specimen-uuid uint) (requesting-curator principal))
  (match (map-get? zephyrian-flora-archive { specimen-uuid: specimen-uuid })
    archive-record (is-eq (get specimen-curator archive-record) requesting-curator)
    false
  )
)

;; Dimensional measurement extraction utility
(define-private (retrieve-dimensional-value (specimen-uuid uint))
  (default-to u0 
    (get dimensional-measurement 
      (map-get? zephyrian-flora-archive { specimen-uuid: specimen-uuid })
    )
  )
)

;; ===============================
;; SPECIMEN REGISTRATION FUNCTIONS
;; ===============================

;; Primary specimen archival registration system
(define-public (register-botanical-specimen (designation (string-ascii 80)) (measurement uint) (description (string-ascii 256)) (genetic-markers (list 8 (string-ascii 40))))
  (let
    (
      (specimen-uuid (+ (var-get specimen-counter) u1))
    )
    ;; Comprehensive input validation protocols
    (asserts! (> (len designation) u0) ERROR_NOMENCLATURE_VIOLATION)
    (asserts! (< (len designation) u81) ERROR_NOMENCLATURE_VIOLATION)
    (asserts! (> measurement u0) ERROR_INVALID_MEASUREMENT_DATA)
    (asserts! (< measurement u2000000000) ERROR_INVALID_MEASUREMENT_DATA)
    (asserts! (> (len description) u0) ERROR_NOMENCLATURE_VIOLATION)
    (asserts! (< (len description) u257) ERROR_NOMENCLATURE_VIOLATION)
    (asserts! (validate-genetic-markers genetic-markers) ERROR_NOMENCLATURE_VIOLATION)

    ;; Permanent archive inscription protocol
    (map-insert zephyrian-flora-archive
      { specimen-uuid: specimen-uuid }
      {
        botanical-designation: designation,
        specimen-curator: tx-sender,
        dimensional-measurement: measurement,
        registration-epoch: block-height,
        scientific-description: description,
        genetic-identifiers: genetic-markers
      }
    )

    ;; Curator access privilege establishment
    (map-insert curator-access-permissions
      { specimen-uuid: specimen-uuid, research-partner: tx-sender }
      { archive-access-granted: true }
    )

    ;; Archive sequence progression
    (var-set specimen-counter specimen-uuid)
    (ok specimen-uuid)
  )
)

;; Alternative specimen registration methodology
(define-public (archive-flora-specimen (designation (string-ascii 80)) (measurement uint) (description (string-ascii 256)) (genetic-markers (list 8 (string-ascii 40))))
  (let
    (
      (specimen-uuid (+ (var-get specimen-counter) u1))
    )
    ;; Botanical designation verification protocols
    (asserts! (> (len designation) u0) ERROR_NOMENCLATURE_VIOLATION)
    (asserts! (< (len designation) u81) ERROR_NOMENCLATURE_VIOLATION)
    ;; Dimensional measurement boundary validation
    (asserts! (> measurement u0) ERROR_INVALID_MEASUREMENT_DATA)
    (asserts! (< measurement u2000000000) ERROR_INVALID_MEASUREMENT_DATA)
    ;; Scientific description compliance verification
    (asserts! (> (len description) u0) ERROR_NOMENCLATURE_VIOLATION)
    (asserts! (< (len description) u257) ERROR_NOMENCLATURE_VIOLATION)
    ;; Genetic marker standards adherence
    (asserts! (validate-genetic-markers genetic-markers) ERROR_NOMENCLATURE_VIOLATION)

    ;; Distributed ledger specimen commitment
    (map-insert zephyrian-flora-archive
      { specimen-uuid: specimen-uuid }
      {
        botanical-designation: designation,
        specimen-curator: tx-sender,
        dimensional-measurement: measurement,
        registration-epoch: block-height,
        scientific-description: description,
        genetic-identifiers: genetic-markers
      }
    )

    ;; Research collaboration permissions initialization
    (map-insert curator-access-permissions
      { specimen-uuid: specimen-uuid, research-partner: tx-sender }
      { archive-access-granted: true }
    )

    ;; Sequential registration tracking advancement
    (var-set specimen-counter specimen-uuid)
    (ok specimen-uuid)
  )
)

;; ===============================
;; ARCHIVE MODIFICATION FUNCTIONS
;; ===============================

;; Specimen record revision and amendment system
(define-public (revise-archive-record (specimen-uuid uint) (updated-designation (string-ascii 80)) (updated-measurement uint) (updated-description (string-ascii 256)) (updated-genetic-markers (list 8 (string-ascii 40))))
  (let
    (
      (archive-record (unwrap! (map-get? zephyrian-flora-archive { specimen-uuid: specimen-uuid }) ERROR_SPECIMEN_NOT_FOUND))
    )
    ;; Archive existence and curatorial authority verification
    (asserts! (specimen-record-exists specimen-uuid) ERROR_SPECIMEN_NOT_FOUND)
    (asserts! (is-eq (get specimen-curator archive-record) tx-sender) ERROR_INVALID_PERMISSIONS)

    ;; Updated information validation protocols
    (asserts! (> (len updated-designation) u0) ERROR_NOMENCLATURE_VIOLATION)
    (asserts! (< (len updated-designation) u81) ERROR_NOMENCLATURE_VIOLATION)
    (asserts! (> updated-measurement u0) ERROR_INVALID_MEASUREMENT_DATA)
    (asserts! (< updated-measurement u2000000000) ERROR_INVALID_MEASUREMENT_DATA)
    (asserts! (> (len updated-description) u0) ERROR_NOMENCLATURE_VIOLATION)
    (asserts! (< (len updated-description) u257) ERROR_NOMENCLATURE_VIOLATION)
    (asserts! (validate-genetic-markers updated-genetic-markers) ERROR_NOMENCLATURE_VIOLATION)

    ;; Archive record modification execution
    (map-set zephyrian-flora-archive
      { specimen-uuid: specimen-uuid }
      (merge archive-record { 
        botanical-designation: updated-designation, 
        dimensional-measurement: updated-measurement, 
        scientific-description: updated-description, 
        genetic-identifiers: updated-genetic-markers 
      })
    )
    (ok true)
  )
)

;; Specimen deregistration and archive removal protocol
(define-public (remove-specimen-archive (specimen-uuid uint))
  (let
    (
      (archive-record (unwrap! (map-get? zephyrian-flora-archive { specimen-uuid: specimen-uuid }) ERROR_SPECIMEN_NOT_FOUND))
    )
    ;; Archive existence and removal authority verification
    (asserts! (specimen-record-exists specimen-uuid) ERROR_SPECIMEN_NOT_FOUND)
    (asserts! (is-eq (get specimen-curator archive-record) tx-sender) ERROR_INVALID_PERMISSIONS)

    ;; Permanent archive record elimination
    (map-delete zephyrian-flora-archive { specimen-uuid: specimen-uuid })
    (ok true)
  )
)

;; ===============================
;; DATA RETRIEVAL QUERY FUNCTIONS
;; ===============================

;; Comprehensive archive visualization generation system
(define-public (generate-specimen-visualization (specimen-uuid uint))
  (let
    (
      (archive-record (unwrap! (map-get? zephyrian-flora-archive { specimen-uuid: specimen-uuid }) ERROR_SPECIMEN_NOT_FOUND))
    )
    ;; Complete visualization data package assembly
    (ok {
      interface-category: "Zephyrian Archive Visualization",
      botanical-designation: (get botanical-designation archive-record),
      specimen-curator: (get specimen-curator archive-record),
      scientific-description: (get scientific-description archive-record),
      genetic-identifiers: (get genetic-identifiers archive-record)
    })
  )
)

;; Optimized minimal archive data extraction
(define-public (fetch-archive-essentials (specimen-uuid uint))
  (let
    (
      (archive-record (unwrap! (map-get? zephyrian-flora-archive { specimen-uuid: specimen-uuid }) ERROR_SPECIMEN_NOT_FOUND))
    )
    ;; Essential archive metrics with computational efficiency
    (ok {
      botanical-designation: (get botanical-designation archive-record),
      specimen-curator: (get specimen-curator archive-record),
      dimensional-measurement: (get dimensional-measurement archive-record)
    })
  )
)

;; Enhanced specimen data compilation for research purposes  
(define-public (compile-research-dataset (specimen-uuid uint))
  (let
    (
      (archive-record (unwrap! (map-get? zephyrian-flora-archive { specimen-uuid: specimen-uuid }) ERROR_SPECIMEN_NOT_FOUND))
    )
    ;; Comprehensive research data package construction
    (ok {
      designation: (get botanical-designation archive-record),
      curator: (get specimen-curator archive-record),
      measurement: (get dimensional-measurement archive-record),
      description: (get scientific-description archive-record),
      markers: (get genetic-identifiers archive-record)
    })
  )
)

;; Ultra-efficient citation-ready archive query
(define-public (retrieve-citation-data (specimen-uuid uint))
  (let
    (
      (archive-record (unwrap! (map-get? zephyrian-flora-archive { specimen-uuid: specimen-uuid }) ERROR_SPECIMEN_NOT_FOUND))
    )
    ;; Minimal citation information for academic reference
    (ok {
      botanical-designation: (get botanical-designation archive-record),
      specimen-curator: (get specimen-curator archive-record)
    })
  )
)

;; Scientific description field isolation utility
(define-public (isolate-scientific-description (specimen-uuid uint))
  (let
    (
      (archive-record (unwrap! (map-get? zephyrian-flora-archive { specimen-uuid: specimen-uuid }) ERROR_SPECIMEN_NOT_FOUND))
    )
    (ok (get scientific-description archive-record))
  )
)

;; ===============================
;; VALIDATION AND UTILITY FUNCTIONS
;; ===============================

;; Comprehensive registration parameter validation system
(define-public (verify-registration-parameters (designation (string-ascii 80)) (measurement uint) (description (string-ascii 256)) (genetic-markers (list 8 (string-ascii 40))))
  (begin
    ;; Botanical nomenclature standards verification
    (asserts! (> (len designation) u0) ERROR_NOMENCLATURE_VIOLATION)
    (asserts! (< (len designation) u81) ERROR_NOMENCLATURE_VIOLATION)
    ;; Dimensional measurement range validation
    (asserts! (> measurement u0) ERROR_INVALID_MEASUREMENT_DATA)
    (asserts! (< measurement u2000000000) ERROR_INVALID_MEASUREMENT_DATA)
    ;; Scientific description quality assurance
    (asserts! (> (len description) u0) ERROR_NOMENCLATURE_VIOLATION)
    (asserts! (< (len description) u257) ERROR_NOMENCLATURE_VIOLATION)
    ;; Genetic marker conformity verification
    (asserts! (validate-genetic-markers genetic-markers) ERROR_NOMENCLATURE_VIOLATION)
    (ok true)
  )
)

