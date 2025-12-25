# plan.md — Implementation Plan

## Phase 0 — Foundations (No business logic)

1. Initialize repository with clean folder structure
2. Add README with scope and non-goals
3. Configure basic build / run scripts (no features)
4. Add environment configuration handling (dev/test only)
5. Verify empty app boots successfully (smoke test)

---

## Phase 1 — Local Persistence Layer (Offline-first core)

6. Design local storage abstraction interface (no implementation)
7. Implement local storage adapter (basic read/write)
8. Write unit tests for local storage read/write
9. Add atomic write mechanism (temp + commit)
10. Write crash-simulation tests for atomic writes
11. Add checksum or version tagging to stored records
12. Write corruption-detection unit tests

---

## Phase 2 — Core Data Models (Pure domain)

13. Define Student model
14. Write unit tests for Student serialization/deserialization
15. Define Chapter model
16. Write unit tests for Chapter model
17. Define Concept model with prerequisite references
18. Write unit tests for prerequisite resolution
19. Define Lesson model with language variants
20. Write unit tests for language variant selection
21. Define Assessment model (MCQ / Numerical)
22. Write unit tests for assessment structure validation
23. Define Progress model
24. Write unit tests for progress state transitions

---

## Phase 3 — Session Lifecycle (Offline-safe)

25. Implement session state machine (start → active → end)
26. Write unit tests for valid/invalid session transitions
27. Implement `/session/start` logic using local progress only
28. Write tests for session resume behavior
29. Implement `/session/end` with forced progress flush
30. Write crash-during-end recovery tests

---

## Phase 4 — Curriculum Navigation

31. Implement chapter list retrieval from local cache
32. Write unit tests for chapter filtering by grade/subject
33. Implement concept lookup within chapter
34. Write unit tests for concept ordering and visibility
35. Implement prerequisite graph traversal (read-only)
36. Write tests for cross-grade prerequisite resolution

---

## Phase 5 — Lesson Loading

37. Implement lesson loader (offline-only)
38. Write unit tests for lesson existence handling
39. Implement bilingual explanation resolver
40. Write unit tests for Hindi–English mapping fallback
41. Add prerequisite presence indicator to lesson payload
42. Write tests for missing prerequisite content handling

---

## Phase 6 — Assessment Engine (Offline)

43. Implement assessment attempt initializer
44. Write unit tests for retry and hint limits
45. Implement MCQ evaluation logic
46. Write unit tests for MCQ correctness
47. Implement numerical answer evaluation (final answer only)
48. Write unit tests for numerical validation
49. Add optional intermediate-step awareness (Maths)
50. Write tests for partial-step correctness handling

---

## Phase 7 — Hints & Failure Handling

51. Implement hint retrieval (pre-bundled only)
52. Write unit tests for hint exhaustion behavior
53. Implement language simplification logic
54. Write unit tests for simplified explanation selection
55. Implement safe failure response for ambiguity
56. Write tests ensuring no guessing/hallucination paths

---

## Phase 8 — Adaptive Difficulty (Maths)

57. Define mastery level thresholds
58. Write unit tests for mastery state transitions
59. Implement difficulty adjustment rules
60. Write tests for upward and downward difficulty changes
61. Ensure adaptation logs are local-only
62. Write tests for adaptation without network

---

## Phase 9 — Prerequisite Recommendation Flow

63. Implement prerequisite gap detection logic
64. Write unit tests for gap detection accuracy
65. Implement `/prerequisite/recommend` response generation
66. Write tests for transparency messaging
67. Implement student-controlled revision trigger
68. Write tests ensuring no auto-redirection

---

## Phase 10 — Progress Persistence

69. Implement `/progress/save` with idempotency
70. Write unit tests for duplicate save handling
71. Implement progress append-only or snapshot strategy
72. Write tests for mid-write crash recovery
73. Implement local progress versioning
74. Write downgrade/upgrade compatibility tests

---

## Phase 11 — Sync Engine (Online-only)

75. Implement sync state machine (idle → syncing → done)
76. Write unit tests for offline sync rejection
77. Implement partial sync handling
78. Write tests for interrupted sync recovery
79. Implement conflict detection logic
80. Write tests for out-of-order progress resolution

---

## Phase 12 — Doubt Resolution Gateway

81. Implement `/doubt/resolve` network availability check
82. Write unit tests for offline rejection
83. Implement mixed-language input normalization
84. Write unit tests for language mixing tolerance
85. Implement ambiguity detection rules
86. Write tests for structured fallback generation

---

## Phase 13 — Language Mapping Reinforcement

87. Implement `/language/map` using cached mappings
88. Write unit tests for missing keyword fallback
89. Implement reinforcement tagging for later review
90. Write tests for non-blocking reinforcement behavior

---

## Phase 14 — End-to-End Offline Journeys

91. Write E2E test: learn lesson offline → quiz → pass
92. Write E2E test: fail → simplify → revise prerequisite
93. Write E2E test: app crash during assessment
94. Write E2E test: multi-day offline usage then sync
95. Write E2E test: low-RAM device simulation

---

## Phase 15 — Regression & Reversibility

96. Add feature flags for adaptive difficulty
97. Write tests ensuring features can be disabled cleanly
98. Add rollback tests for progress schema changes
99. Add invariant checks (no data loss, no blocking)
100. Final offline-first compliance audit
