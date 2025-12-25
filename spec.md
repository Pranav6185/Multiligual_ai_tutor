# Problem Statement
Build a prototype of a Multilingual AI Tutor for rural Class 8–9 students that enables offline learning of core academic concepts, reduces language-based confusion, and adapts learning difficulty based on student performance. The system must function reliably on low-end shared Android devices with intermittent internet connectivity, while preserving learning progress and supporting multilingual comprehension aligned with board-level terminology.

---

# Functional Requirements

- **R1**: Support structured learning flows for Class 8–9 Mathematics, Science, and English.
- **R2**: Provide chapter-based navigation familiar to students, internally mapped to concept-level nodes and prerequisites.
- **R3**: Enable offline access to lessons and quizzes for all supported subjects.
- **R4**: Provide bilingual explanations using Hindi for conceptual understanding and English for board-level terminology.
- **R5**: Allow mixed-language (Hindi + English) student input with high tolerance for spelling and grammatical errors.
- **R6**: Conduct assessments using MCQs and numerical answers.
- **R7**: Evaluate Mathematics answers with awareness of intermediate steps where applicable.
- **R8**: Implement limited retry attempts with contextual hints during assessments.
- **R9**: Adapt Mathematics question difficulty based on student performance.
- **R10**: Detect prerequisite knowledge gaps and explicitly inform students when lower-grade concepts are involved.
- **R11**: Allow student-controlled detours to prerequisite revision content.
- **R12**: Persist student learning progress offline and synchronize when connectivity is available.
- **R13**: Provide safe failure behavior for ambiguous inputs by converting them into structured choices or prompting retries.
- **R14**: Maintain a tutor tone that encourages thinking and may explicitly state simplifications.

---

# Non-Functional Requirements

## Performance
- Must run smoothly on Android devices with 2–3 GB RAM.
- Offline lesson access and quiz execution must not depend on network latency.
- Synchronization should be resilient to intermittent connectivity.

## Security
- Prevent offline progress corruption due to app crashes or incomplete writes.
- Detect and safely handle partial or failed synchronization attempts.
- Ensure local data integrity to avoid accidental or intentional tampering.

## Scalability
- Curriculum structure must allow future expansion to other grades and subjects.
- Language mappings should support adding additional native languages without redesign.

---

# Constraints

- **Tech Stack**: Stack-agnostic; no platform, framework, or language is mandated at this stage.
- **Libraries to Avoid**: Avoid dependencies that require continuous internet connectivity for core learning flows.
- **Backward Compatibility**: Progress data must remain readable across app updates within the prototype lifecycle.

---

# Architecture Decisions

- Structured, chapter-first learning flow is chosen to align with student and teacher familiarity.
- Hybrid curriculum modeling (chapters externally, concept graph internally) enables prerequisite regression without confusing the learner.
- Offline content and online intelligence are separated to reflect rural connectivity realities.
- Multilingual explanations explicitly distinguish between native-language cognitive support and board-language academic accuracy.
- APIs are modeled around **business actions**, not CRUD operations, to reflect learning workflows.

---

# Data Models / APIs

## Core Entities

### Student
- id
- grade
- preferredLanguage
- boardLanguage

### Chapter
- id
- subject
- grade
- title

### Concept
- id
- chapterId
- prerequisites
- difficultyLevel

### Lesson
- id
- conceptId
- languageVariants

### Assessment
- id
- conceptId
- type (MCQ / Numerical)
- difficultyLevel

### Progress
- studentId
- conceptId
- attempts
- masteryLevel
- lastUpdated

### Relationships
- Chapters contain multiple Concepts.
- Concepts may reference prerequisites across grades.
- Lessons and Assessments are mapped to Concepts.
- Progress links Students to Concepts over time.

---

## APIs
(APIs represent **learning and business actions**, not direct table CRUD.)

### POST /session/start
- Initializes a learning session
- Loads last consistent offline progress
- Resolves language preferences
- Returns resume point

### GET /chapters
- Returns chapter list for subject and grade
- Served from local cache when offline

### GET /lessons/load
- Loads lesson content for a concept
- Resolves Hindi ↔ English explanation mapping
- Indicates prerequisite availability

### POST /assessment/start
- Starts an assessment attempt
- Selects questions based on mastery level
- Sets retry and hint limits

### POST /assessment/submit
- Evaluates MCQ and numerical answers
- Considers intermediate steps (Maths)
- Updates mastery and difficulty adaptation

### POST /assessment/hint
- Provides contextual hints
- Simplifies language before difficulty changes

### POST /prerequisite/recommend
- Detects prerequisite gaps
- Explains why revision is suggested
- Requires student confirmation to proceed

### POST /prerequisite/revise
- Loads lower-grade prerequisite content
- Tracks revision as student-initiated

### POST /progress/save
- Atomically persists progress locally
- Ensures corruption-safe writes
- Queues updates for sync

### POST /progress/sync
- Syncs offline progress when online
- Handles partial sync and conflict resolution
- Requires server acknowledgment before cleanup

### POST /doubt/resolve
- Accepts student doubts (text/voice metadata)
- Handles mixed-language input
- Converts ambiguity into structured options
- Online-only; fails clearly when offline

### POST /language/map
- Maps Hindi explanations to English board terms
- Reinforces academic vocabulary

### POST /session/end
- Ends learning session
- Flushes progress to local storage
- Idempotent and offline-safe

---

# Edge Cases

- Mixed-language input with ambiguous meaning
- Correct final answer but flawed intermediate reasoning
- Repeated failures due to missing lower-grade concepts
- App crash during offline progress write
- Partial synchronization due to connectivity drop
- Student skips recommended prerequisite revision
- Local data corruption or tampering attempt

---

# Testing Strategy

## Unit Testing
- Concept mastery evaluation logic
- Progress persistence and recovery
- Language mapping correctness

## Integration Testing
- Offline → online synchronization flows
- Adaptive difficulty transitions
- Prerequisite recommendation behavior

## End-to-End (E2E) Testing
- Full offline learning journey followed by sync
- Device testing on low-RAM Android phones
- Network drop simulation during assessments

## Automation Expectations
- Automated regression tests for offline data integrity
- Simulated partial sync and crash recovery scenarios
- Automated multilingual content consistency checks

---

# Out of Scope

- Board exam preparation or score guarantees
- Replacement of school teachers
- Live teacher or mentor interaction
- Parent dashboards or monitoring tools
- Competitive exam preparation
- Open-ended conversational AI tutoring
- Student-generated content
- Gamification elements (badges, points, streaks)
