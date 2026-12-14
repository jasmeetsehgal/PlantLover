# PlantLover — Product, Architecture, and Low-Level Design

This document is the implementation source of truth for PlantLover v1. Follow
the decisions and acceptance criteria below rather than introducing alternatives
or waiting for additional product guidance. If a necessary detail is genuinely
unspecified, choose the simplest option consistent with this document and record
the decision in the code or project documentation.

## 1. Product summary

PlantLover is an offline-first mobile plant-care companion. It helps a user
catalogue household plants, identify or select a likely plant, get practical
care guidance, keep a care schedule, and optionally receive reminders.

### Product goals

1. Make it quick to add and revisit plants.
2. Provide clear, understandable care guidance without implying a diagnosis is
   certain when it is not.
3. Make the next care action obvious and record when the user completes it.
4. Keep plant data and photos on the device in v1.
5. Encourage consistent care with optional, clearly explained achievements.

### Non-goals for v1

- Accounts, cloud sync, social features, or a backend.
- Automated image recognition or claims of expert disease diagnosis.
- E-commerce, plant community content, or user-generated species entries.
- iOS release or platform-specific polish beyond keeping the Flutter project
  portable. Android is the first supported and tested platform.
- A complicated points economy, streak penalties, leaderboards, or paid features.

## 2. Target users and primary journeys

### Add a plant

1. User taps **Add plant**.
2. User takes or selects a plant photo, or skips the photo.
3. App guides the user to capture a clear photo and explains that v1
   identification is based on guided selection, not automatic image analysis.
4. User searches and selects a species from the bundled knowledge base, or
   chooses **I don't know**.
5. User enters a plant name (required) and optional location and notes.
6. App saves the plant and creates care tasks when a known species was selected.
   For an unknown species, user can add custom tasks later.

### Check and complete care

1. Dashboard shows overdue and upcoming care tasks, grouped by date and plant.
2. User opens a task, reads its guidance, and marks it done.
3. App records completion time and calculates the task's next due date.
4. If the action earns an achievement, the app explains why and shows it without
   blocking the care workflow.

### Review a plant

1. User opens a plant from the dashboard or plant list.
2. Plant detail shows its photo, name, species, location, notes, health/care
   guidance, and upcoming tasks.
3. User can edit details, update the photo, complete a task, or delete the plant
   after confirming the destructive action.

### Configure reminders

1. Reminders are off until the user opts in.
2. User can enable reminders globally and choose a preferred local reminder time.
3. User can enable or disable notifications for each task.
4. Denied notification permission must not prevent use of any other feature.

## 3. Platform and fixed technology decisions

- **Framework/language:** Flutter and Dart; Android is the v1 release target.
- **UI:** Material 3 with a calm botanical visual identity, accessible contrast,
  scalable text, and responsive layouts.
- **Navigation/state:** `go_router` for routing and Riverpod for dependency
  injection and reactive feature state.
- **Local database:** Drift over SQLite. Schema changes use Drift migrations.
- **Photos:** `image_picker` for camera/gallery input. Copy selected images into
  app-private persistent storage; store only the resulting relative path in the
  database. Do not retain temporary picker paths.
- **Notifications:** `flutter_local_notifications` with timezone-aware local
  scheduling. The app must remain useful if the plugin or permission is
  unavailable.
- **IDs:** UUID strings generated on device.
- **Date/time:** Store event timestamps as UTC instants; calculate due dates and
  display/schedule notifications in the device's local timezone.
- **Network:** No network dependency in v1. Species and care content ship as
  bundled, versioned data.
- **Tests:** Dart unit tests for domain logic/repositories, widget tests for
  key screens and flows, and Android build validation.

Use maintained compatible package versions at implementation time. Do not
introduce a second state-management, database, or routing framework.

## 4. Architecture

Use a feature-first, layered architecture. UI code must not issue SQL, access
the filesystem, or calculate care schedules directly.

```text
lib/
  main.dart
  app/
    app.dart                 # MaterialApp.router, theme, app-level providers
    router.dart              # Route table and navigation helpers
    theme/                   # Colors, typography, spacing, component themes
  core/
    database/                # Drift database, tables, generated code, migrations
    errors/                  # Typed domain/repository errors
    notifications/           # Notification adapter and permission handling
    storage/                 # App-private photo storage adapter
    widgets/                 # Shared buttons, empty/error/loading states
  features/
    dashboard/
      data/
      domain/
      presentation/
    plants/
      data/
      domain/
      presentation/
    diagnosis/
      data/
      domain/
      presentation/
    care/
      data/
      domain/
      presentation/
    achievements/
      data/
      domain/
      presentation/
    settings/
      presentation/
```

Keep files grouped by responsibility; the sketch is a guide, not a requirement
to create empty folders. Generated Drift files are generated by tooling and must
not be manually edited.

### Dependency direction

`presentation -> domain <- data`. Domain types and service contracts must not
depend on Flutter widgets, Drift rows, or notification plugin types. Implement
repository and platform interfaces in data/core and inject them with Riverpod.

### Main domain interfaces

- `PlantRepository`: create, update, delete, get by ID, observe all plants.
- `CareTaskRepository`: create/update tasks, observe tasks by plant and due
  status, complete a task transactionally, and retrieve completion history.
- `DiagnosisService`: search bundled species and return care guidance for a
  selected species. Keep the interface replaceable by a future remote provider,
  but v1 implementation must be local and deterministic.
- `PhotoStorage`: import a picked image, return a relative path, delete an
  owned image, and resolve a stored path for display.
- `ReminderScheduler`: request permission, schedule/update/cancel a task
  reminder, and cancel all reminders for a task or plant.
- `AchievementService`: evaluate qualifying events, persist unlocked
  achievements idempotently, and expose earned achievements.

Repository operations return typed results/errors. Do not silently substitute
empty data when database, photo, or notification operations fail. Show a
recoverable error in the UI and preserve existing user data.

## 5. Data design

Use Drift tables with foreign keys enabled. All table IDs are UUID strings.
Use UTC epoch-millisecond timestamps for persisted instants and ISO country-
neutral string values for enums. Validate user input at the domain boundary.

### `plants`

| Column | Type | Rules |
|---|---|---|
| `id` | text | Primary key, UUID |
| `display_name` | text | Required, trimmed, 1–60 characters |
| `species_id` | text nullable | References bundled species ID; null means unknown/custom |
| `photo_path` | text nullable | Relative path inside app-private photo storage |
| `location` | text nullable | Trimmed, max 80 characters |
| `notes` | text nullable | Trimmed, max 1000 characters |
| `created_at` | integer | UTC epoch milliseconds |
| `updated_at` | integer | UTC epoch milliseconds |

Deleting a plant deletes its care tasks and task history and removes its owned
photo. Confirm before deleting. If photo deletion fails, surface/log the error
and avoid leaving a dangling database reference.

### Bundled `species` model (read-only)

Species content is a checked-in, versioned JSON asset parsed at startup. Each
entry has: stable `id`, common name, optional scientific name, searchable
aliases, short description, light guidance, watering guidance, feeding guidance,
and zero or more default care-task templates. Keep the initial catalogue small
but useful (at least 10 common indoor species) and ensure each entry has
conservative, non-prescriptive guidance.

Species data is not user-editable and is not copied into each plant row. A
missing/invalid asset is an explicit startup/content error, not an empty
catalogue success state.

### `care_tasks`

| Column | Type | Rules |
|---|---|---|
| `id` | text | Primary key, UUID |
| `plant_id` | text | Required foreign key to `plants`, cascade on delete |
| `title` | text | Required, trimmed, max 80 characters |
| `task_type` | text | `watering`, `feeding`, `light_check`, `pruning`, `repotting`, `custom` |
| `instructions` | text nullable | Max 1000 characters |
| `interval_days` | integer nullable | Positive when recurring; null for unscheduled/manual task |
| `next_due_at` | integer nullable | UTC epoch milliseconds; null when not scheduled |
| `reminder_enabled` | boolean | Defaults false |
| `created_at` | integer | UTC epoch milliseconds |
| `updated_at` | integer | UTC epoch milliseconds |

### `care_completions`

| Column | Type | Rules |
|---|---|---|
| `id` | text | Primary key, UUID |
| `task_id` | text | Required foreign key to `care_tasks`, cascade on delete |
| `completed_at` | integer | UTC epoch milliseconds |
| `note` | text nullable | Optional user note, max 500 characters |

On completion, insert a completion record and update `next_due_at` in one
database transaction. For a recurring task, the next due instant is completion
time plus `interval_days`; for a non-recurring task, leave `next_due_at` null.
Do not silently backfill missed intervals or create multiple catch-up tasks.

### `unlocked_achievements`

| Column | Type | Rules |
|---|---|---|
| `achievement_id` | text | Primary key; stable ID from achievement catalogue |
| `unlocked_at` | integer | UTC epoch milliseconds |

Achievement unlocks are unique and idempotent. The catalogue itself is
code-defined with stable IDs, title, description, icon key, and predicate
metadata. Do not persist derived progress that can be calculated from plant and
completion records.

### Required indexes and integrity

- Index `care_tasks(plant_id)` and `care_tasks(next_due_at)`.
- Index `care_completions(task_id, completed_at)`.
- Enforce foreign keys and cascade deletes for plant-owned data.
- Use transactions for plant creation with default tasks, task completion, and
  plant deletion.
- A database migration must preserve existing user data. Include migration tests
  whenever a schema change is introduced.

## 6. Care guidance, diagnosis, and scheduling rules

### Diagnosis v1

- V1 does **not** infer a species or disease from a photo.
- The photo flow gives concise capture hints: use natural light, include the
  whole plant, focus on leaves, and avoid strong backlighting.
- User searches/selects a bundled species or chooses unknown. Search is
  case-insensitive across common name, scientific name, and aliases.
- Selecting a species shows its guidance and offers to create default tasks.
- Unknown species can still be saved; no species-specific diagnosis or default
  schedule is fabricated.
- Describe results as general care guidance, not a guaranteed diagnosis. Tell
  users to verify plant-specific needs and local conditions.

### Care task generation

- Templates come only from the selected species asset.
- A task template has task type, title, instructions, and optional interval in
  days.
- For a recurring template, set first due date to the current local calendar day
  at the app's default reminder time, converted to UTC. If reminders are off,
  due time still uses local start-of-day for predictable dashboard grouping.
- Allow the user to edit or delete generated tasks. Custom tasks are supported.
- Never create a watering interval for an unknown plant without user input.

### Due and overdue

- A scheduled task is overdue when `next_due_at` is earlier than the current
  instant; otherwise it is upcoming.
- Dashboard groups task dates using device-local calendar dates.
- Within a group, sort by due time, then plant name, then task title.
- Completion advances only that task. It does not alter other care tasks.

## 7. Achievement design

Achievements are optional positive feedback for useful care actions. They must
never shame users for missed care, require notification permission, or gate core
functionality. Unlock each achievement once and present a small, dismissible
confirmation after the triggering action.

| Stable ID | Name | Unlock condition |
|---|---|---|
| `first_plant` | First plant | Save the first plant |
| `plant_collector_5` | Growing collection | Have 5 plants at the same time |
| `first_care` | A little care goes a long way | Complete the first care task |
| `care_tasks_10` | Consistent carer | Complete 10 care tasks total |
| `photo_added` | Picture perfect | Save a plant with a photo |

Evaluation runs after the relevant successful database transaction. A failure
to evaluate/show an achievement must not roll back a plant save or task
completion; report/log the error and retry evaluation on next app startup.
The achievement screen lists locked and unlocked achievements, with unlock
date for earned items and plain-language progress where it can be calculated
reliably. For count-based locked achievements show current/target counts.
Achievement state is local and is not synchronized in v1.

## 8. Screens and interaction details

Use a bottom navigation bar with **Today**, **Plants**, and **Achievements**.
Settings is reached from the Today app bar. Use standard system back behavior.

### Today / dashboard

- Header: greeting/date and a clear **Add plant** action.
- Sections: overdue care, due today, upcoming, and a plant summary.
- Each task row shows task title, plant name, due label, and completion action.
- Empty states guide users to add a plant or explain that nothing is due.
- Loading and recoverable error states are explicit.
- Tapping a task opens task/plant context; completing it gives immediate feedback.

### Plants list

- Search by plant display name, species name, or location.
- Show photo placeholder, display name, species or “Species unknown”, and
  location when provided.
- Provide add, edit, and delete actions; delete always requires confirmation.
- Empty state includes an add action.

### Add/edit plant

- Fields: display name (required), species (optional), location (optional),
  notes (optional), photo (optional).
- Species selection is a searchable catalogue screen with an unknown option.
- Photo selection can use camera or gallery. If camera permission is denied,
  explain the issue and keep manual/gallery entry available.
- Validate lengths and required values inline. Preserve form input after a
  recoverable save/photo failure.
- After successful save, navigate to plant detail and confirm success.

### Plant detail

- Show photo or placeholder, plant name, species/unknown, location, and notes.
- Show care summary and that species guidance is general.
- Show upcoming/overdue tasks and completion history.
- Actions: edit, add custom task, edit/delete task, and delete plant.

### Care task form/detail

- Fields: title, type, instructions, optional recurring interval, optional
  reminder toggle.
- A reminder toggle is unavailable or presented with a permission explanation
  if notifications cannot be scheduled; the task itself remains usable.
- Completion has a clear confirmation and optional note.

### Achievements

- Show all five achievements with icon, title, description, locked/unlocked
  state, progress when computable, and unlock date.
- Use the same card/list patterns as the rest of the app; do not make
  achievements a modal or mandatory onboarding step.

### Settings

- Global reminders on/off and preferred local reminder time.
- Notification permission status and a link/action to system settings when
  permission was denied.
- About, app version, and privacy statement: v1 stores plants/photos locally and
  does not send them to a server.

## 9. Reminders and lifecycle

- Request Android notification permission only after a user explicitly enables
  reminders, with a brief explanation first.
- Schedule one notification per enabled task with a due date. Notification
  content includes task title and plant name; do not include private notes.
- Use a deterministic notification ID derived from the task ID so updates
  replace existing schedules rather than duplicate them.
- Reschedule on task edits, completion, reminder-time changes, or app startup
  reconciliation. Cancel on task/plant deletion or reminder disable.
- Reconcile pending notifications against database state at startup; local
  database state is authoritative.
- Handle timezone changes and daylight-saving transitions by rebuilding future
  local schedules from stored UTC instants.
- Surface scheduling failures and let the user continue without reminders.

## 10. Design system and accessibility

- Material 3, light theme for v1; use a coherent green botanical palette with
  neutral backgrounds. Do not rely on color alone to convey overdue/completed.
- Define reusable color, spacing, typography, and shape tokens in `app/theme`.
- Prefer readable body text, minimum 48dp touch targets, semantic labels for
  icon-only buttons, and sufficient text/background contrast.
- Support system text scaling and Android back navigation.
- Every primary screen has loading, empty, and error states where applicable.
- Avoid decorative motion that delays interactions; honor reduced-motion/system
  accessibility preferences.

## 11. Privacy, reliability, and error handling

- Keep all plant data and imported photos in app-private storage in v1.
- Do not request location, contacts, account, or network permissions.
- Do not upload photos or plant data. No analytics or crash-reporting SDK is
  required for v1.
- Deleting a plant removes associated database records and its owned photo.
- Do not expose local file paths in user-facing text or logs.
- Use typed errors and user-readable recovery actions. Never swallow database,
  photo, or notification exceptions or report a failed operation as successful.
- Notification failure must not invalidate plant/task data. Database failure
  must not show a success state.
- Ensure app restart restores plants, tasks, achievements, and photos.

## 12. Implementation sequence

Work in these milestones in order. Each milestone must meet its acceptance
criteria before starting dependent feature work. Keep the app buildable after
each milestone.

### M0 — Flutter foundation and navigation

- Create Android-first Flutter project and establish the package structure.
- Add Material 3 theme, router, Riverpod setup, and bottom navigation shell.
- Add app-level error/loading/empty components and basic accessibility defaults.

**Acceptance:** app launches on Android; all three tabs and Settings navigate;
theme and layout render without overflow on a small phone; `flutter analyze`
passes.

### M1 — Database and plant catalogue

- Define Drift schema, migrations, DAOs/repositories, and typed domain models.
- Implement plant list, add/edit form, detail, search, and confirmed deletion.
- Add photo import/storage and cleanup behavior.

**Acceptance:** plant CRUD and search work offline; app restart preserves data
and photos; deleting a plant removes its tasks/photo; repository and migration
tests pass.

### M2 — Species knowledge and guided photo flow

- Add versioned bundled species JSON with at least 10 indoor plants.
- Implement catalogue parsing/search and `DiagnosisService`.
- Build capture guidance, camera/gallery selection, species selection, and
  unknown-species paths.

**Acceptance:** no screen claims automatic recognition; species search matches
aliases case-insensitively; known and unknown plants can both be saved; invalid
catalogue data is surfaced explicitly.

### M3 — Care schedule and task completion

- Add task templates, custom task CRUD, task lists, completion history, and
  transactional completion/rescheduling.
- Add Today dashboard due grouping and task states.

**Acceptance:** generated tasks match the selected species templates; unknown
plants receive no fabricated schedule; completion creates one history record
and advances only the completed task; due grouping follows local dates.

### M4 — Reminders and achievements

- Add opt-in notification permission flow, task scheduling, and startup
  reconciliation.
- Add achievement evaluation, persistence, achievement tab, and non-blocking
  unlock feedback.

**Acceptance:** reminders are off by default and failure does not block care;
schedule updates/deletions reconcile correctly; every achievement unlocks at
its documented threshold exactly once and progress survives restart.

### M5 — Polish, validation, and release readiness

- Complete responsive/accessibility pass, error/empty states, and privacy/about
  content.
- Add focused widget/integration coverage for primary journeys.
- Run formatting, analysis, tests, and Android release build.

**Acceptance:** all checks below pass; no known data-loss, crash-on-empty, or
permission-denial blocker remains.

## 13. Testing and verification requirements

### Unit tests

- Species asset parsing, invalid data errors, and case-insensitive search.
- Due/overdue classification and local-day grouping around midnight and
  timezone boundaries.
- Task completion interval calculation and non-recurring behavior.
- Achievement predicates at just-below, exact, and above thresholds.
- Repository transaction behavior and typed error propagation.

### Widget/integration tests

- Add a known-species plant and verify its generated care tasks.
- Add an unknown-species plant and verify no default schedule is invented.
- Complete a recurring task, restart/reload state, and verify history and next
  due date.
- Deny notification permission and verify plant/care flows continue.
- Delete a plant and verify associated tasks and photo are removed.
- Verify achievement unlock feedback is dismissible and does not block the
  triggering action.

### Required checks before release

Run the repository's configured equivalents of:

1. `dart format --set-exit-if-changed .`
2. `flutter analyze`
3. `flutter test`
4. `flutter build apk --release`

If a command is unavailable because the project is not scaffolded yet, create
the project in M0 before treating that check as applicable. Report any
environment limitation explicitly; do not claim a check passed if it was not
run.

## 14. Definition of done

V1 is complete when:

- The Android app builds and launches.
- A user can add, edit, search, view, and delete plants entirely offline.
- Photos persist in app-private storage and are cleaned up with their plant.
- Bundled species guidance is searchable, and unknown species remains a valid
  path.
- Care tasks can be generated, customized, completed, and rescheduled
  correctly.
- The dashboard accurately communicates what is due next.
- Reminders are opt-in and nonessential to core functionality.
- The five documented achievements work, persist, and never punish missed care.
- Data remains after restart; destructive actions are confirmed.
- Accessibility, error handling, privacy statements, tests, analysis, and
  Android release build meet the requirements above.
