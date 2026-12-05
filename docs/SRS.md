# Software Requirements Specification — أهدافي (Ahdafi)

Version 0.6 (Phase 6 – Statistics & Insights)

## 1. Introduction

### 1.1 Purpose
This document defines the requirements and development scope of **أهدافي (Ahdafi)**, a personal goal management application for Android.

### 1.2 Product overview
Ahdafi helps a single user define, track and review personal goals. All data stays on the device. There are no accounts, no servers and no third-party backend services.

### 1.3 Definitions
| Term | Meaning |
|------|---------|
| RTL / LTR | Right-to-left / left-to-right text direction |
| ARB | Application Resource Bundle, the file format used for Flutter localization |
| M3 | Material Design 3 |

## 2. Overall Description

### 2.1 Users
One local user per device. No authentication.

### 2.2 Platform and technology
| Item | Decision |
|------|----------|
| Framework / language | Flutter / Dart (null safety) |
| Target | Android |
| State management | Provider |
| Local preferences | shared_preferences |
| Localization | flutter_localizations + intl, ARB files |
| Design system | Material Design 3 |

### 2.3 Constraints
- No authentication.
- No Firebase or other cloud backend.
- Minimal dependencies (provider, shared_preferences, flutter_localizations, intl).
- No hardcoded interface text.

## 3. Architecture

Feature-first modular structure:

```
lib/
  main.dart
  app/            app.dart, router/, localization/ (ARB files)
  core/           theme/, constants/, utils/
  features/       dashboard/, goals/, achievements/, review/, settings/
  shared/         widgets/
```

Each feature may contain `data/`, `domain/` and `presentation/` (screens, widgets, providers). Business logic lives in providers and repositories, never inside widgets.

## 4. Functional Requirements

### 4.1 Phase 1 (this phase)

| ID | Requirement |
|----|-------------|
| FR-01 | The app supports Arabic (`ar`) and English (`en`). |
| FR-02 | Arabic uses RTL layout; English uses LTR layout. |
| FR-03 | The user can switch language in Settings. |
| FR-04 | The selected language persists across restarts. Arabic is the default. |
| FR-05 | The app provides Light and Dark themes based on Material 3. |
| FR-06 | The user can choose Light, Dark or System theme in Settings. |
| FR-07 | The selected theme persists across restarts. |
| FR-08 | A bottom navigation bar offers Home, Goals, Achievements and Settings; each tab keeps its state when switching. |
| FR-09 | The dashboard shows the app name, a welcome section, Total Goals, Completed Goals and In Progress cards, an Overall Progress section, an Upcoming Deadlines section and an Add Goal button, using placeholder data only. |
| FR-10 | Goals and Achievements are placeholder screens. |

### 4.2 Phase 2 – UI/UX refinement (this phase)

Scope: presentation only. All goal data is **mock data**; there is no storage, CRUD or real calculation.

| ID | Requirement |
|----|-------------|
| FR-11 | A central design system defines colours (including success/warning/danger/info), typography, spacing, radii, motion, and component themes for cards, buttons, inputs, chips and navigation, in light and dark mode. |
| FR-12 | The Dashboard shows branding, today's date, a welcome message, four statistics (Total, Completed, In Progress, Overdue), an overall progress ring with percentage, a Current Goals preview, Upcoming Deadlines with date badges, and an Add Goal button. No profile or account UI. |
| FR-13 | The Goals screen shows a title and description, a search field, category filters, status filters, sort options, goal cards (title, category, priority, status, progress, deadline) and an empty state with a "clear filters" action. |
| FR-14 | The Achievements screen shows the completed-goals count, achievement cards (category, completion date) and an empty state. |
| FR-15 | The Settings screen is organised into Appearance (Light, Dark, System default), Language (Arabic, English) and Other (notification toggle – visual only, About Ahdafi, application version). Language and theme persistence from Phase 1 is preserved. |
| FR-16 | Bottom navigation uses Material 3, correct RTL/LTR behaviour, a fade transition between pages, and preserves page state. |
| FR-17 | Every visible string, including sample goal titles, comes from the ARB files in Arabic and English. Numbers and dates follow the selected locale. |
| FR-18 | Layouts avoid overflow, scroll correctly, respect safe areas and support larger font scales. |

Goal models and list logic (search, filter, sort) are separated from widgets so a data layer can be added later without redesigning the UI.

### 4.3 Phase 3 – Local database and goal management (this phase)

| ID | Requirement |
|----|-------------|
| FR-19 | Goals are stored in a local SQLite database (`sqflite`, `path`) in a `goals` table with: id, title, description, category, priority, startDate, deadline, status, createdAt, updatedAt. The app works fully offline and data persists across restarts. |
| FR-20 | The user can create, view, edit and delete goals. Deleting always asks for confirmation. |
| FR-21 | Categories: Education, Career, Personal Development, Health, Finance, Relationships, Travel, Other. Priorities: Low, Medium, High. Statuses: Not Started, In Progress, Completed, Paused, Cancelled. |
| FR-22 | Validation: title required (max 100 characters); description optional (max 500); deadline required and not before the start date. Errors are shown in the selected language. |
| FR-23 | The Add Goal buttons, Goals list, goal details, Achievements and Dashboard use stored goals instead of mock data. |
| FR-24 | Dashboard figures come from the database: total, completed, in progress, overdue (open goals past their deadline), overall progress = completed ÷ non-cancelled goals, current goals and upcoming deadlines. |
| FR-25 | Achievements lists completed goals; the completion date shown is the goal's last update time. |
| FR-26 | Database access goes through a `GoalsRepository` interface (SQLite implementation) used by a Provider; the UI never calls the database directly. |

Per-goal progress percentages arrive in Phase 4 together with tasks.

### 4.4 Phase 4 – Tasks and progress (this phase)

| ID | Requirement |
|----|-------------|
| FR-27 | Every task belongs to an existing goal. Task fields: id, goalId, title, description, priority (Low, Medium, High), status (Not Started, In Progress, Completed), optional dueDate, createdAt, updatedAt. |
| FR-28 | The user can create, view, edit and delete tasks (deletion asks for confirmation), change a task's status (checkbox, menu or details screen) and mark it completed. |
| FR-29 | Validation: title required (max 100 characters), description optional (max 500), due date optional and not before the goal's start date. Errors are localized. |
| FR-30 | Tasks are stored in a `tasks` table with a foreign key to `goals` (`ON DELETE CASCADE`). The database version is 2; upgrading from version 1 only adds the table and keeps all goals. |
| FR-31 | Deleting a goal deletes its tasks in the same transaction. Deleting a task never affects the goal. |
| FR-32 | Goal progress = completed tasks ÷ total tasks. Goals without tasks show 0%. Progress updates immediately when a task changes. |
| FR-33 | Goal progress is separate from the goal's status: completing all tasks never marks a goal as Completed. |
| FR-34 | Goal Details has a Tasks section (list, Add Task, empty state) and a progress card; goal cards show a progress bar, percentage and "x of y tasks completed". |
| FR-35 | Task access goes through a `TasksRepository` interface (SQLite implementation) used by `TasksProvider`; widgets never call the database directly. |

Dashboard statistics are unchanged (they describe goals); goal cards on the Dashboard show task-based progress.

Not included in Phase 4: notifications or reminders, subtasks, recurring tasks.

### 4.5 Phase 5 – Reminders and notifications (this phase)

| ID | Requirement |
|----|-------------|
| FR-36 | Reminders are local notifications scheduled on the device (`flutter_local_notifications`). They work offline and use no server or Firebase. Android is supported; other platforms use a scheduler that does nothing, without errors. |
| FR-37 | Each task and each goal stores reminder options: enabled, one day before, on the due date/deadline, and an optional own reminder time (default 9:00 AM from the notification settings). |
| FR-38 | A task without a due date has no scheduled reminders. Completed tasks have no reminders; re-opening a task schedules them again. Editing the due date reschedules, and deleting a task cancels them. |
| FR-39 | Goal reminders follow the deadline. Completed or cancelled goals have no reminders; changing the deadline updates them and deleting a goal cancels them. Tasks of a completed or cancelled goal are not reminded either. |
| FR-40 | A Notification Settings screen (Settings → Notifications) has a master switch, task reminders, goal reminders, the default reminder time and an explanation of the Android permission. All settings persist. |
| FR-41 | Reminders whose time has already passed are never scheduled; the forms tell the user when one is skipped. |
| FR-42 | The app asks for the Android notification permission only when the user turns notifications or a reminder on, and explains what to do if it is denied. |
| FR-43 | Scheduling uses inexact alarms, so no exact-alarm permission is required. Reminders are re-scheduled after a device reboot (plugin boot receiver) and reconciled with the database whenever the app starts or goals, tasks, settings, language or permission change. |
| FR-44 | Every notification has a stable id derived from the goal or task id and the slot (day before / on the date), so re-scheduling replaces instead of duplicating. Obsolete notifications are cancelled. |
| FR-45 | Database version 3 adds `reminderEnabled`, `reminderDayBefore`, `reminderOnDate` and `reminderMinutes` to `goals` and `tasks`. Existing rows keep all data and start with reminders off. |

Android project changes needed for this phase are listed in `docs/ANDROID_SETUP.md`.

### 4.6 Phase 6 – Statistics and insights (this phase)

| ID | Requirement |
|----|-------------|
| FR-46 | An Insights tab shows goal figures (total, completed, active, overdue) and task figures (total, completed, pending, completion rate), calculated from the stored goals and tasks. They refresh whenever goals or tasks change. |
| FR-47 | Goal figures and task figures are separate. Active means not completed and not cancelled; cancelled goals are never active or overdue. Task completion never changes a goal's status. |
| FR-48 | A Daily / Weekly / Monthly filter shows completed tasks per day (last 7 days), per week (last 8 weeks) or per month (last 6 months), the total for the period, and the trend compared with the previous period of the same length. |
| FR-49 | Periods use the device's local time. Days start at local midnight, weeks start on the language's first weekday, months are calendar months, and the current day, week or month is the last bar. |
| FR-50 | Completion activity uses only real completion dates: `tasks.completedAt`, set when a task becomes completed and cleared when it is re-opened. Tasks completed before this feature have no date and are never placed on the chart (the screen says how many there are). `updatedAt` is never used. |
| FR-51 | Charts: completed tasks over time (bar), task status distribution (donut), task-based progress per goal, and goals by category. They show zero values and empty data safely, follow the reading direction and avoid double counting. |
| FR-52 | An activity history is stored in SQLite (`activity_events`: type, item id, item title snapshot, old and new status, time). It records goal created/completed/status changed/deleted and task created/completed/status changed/deleted from now on, shown newest first with Arabic and English descriptions and an empty state. No past activity is invented. |
| FR-53 | Database version 4 adds `tasks.completedAt`, the `activity_events` table and indexes. Existing goals, tasks, reminder settings and preferences are preserved. |
| FR-54 | The Insights screen has loading, error and empty states and works in Arabic (RTL) and English (LTR). |

Calculations live in the domain layer (`OverviewStats`, `CompletionSeriesCalculator`, `InsightsCalculator`) and the activity events are created by `ActivityEventFactory`, so widgets contain no SQL or statistics logic. Charts are drawn with Flutter's own canvas; no charting package is used.

### 4.7 Later phases (out of scope for Phases 1–6)
Scope to be confirmed before each phase starts.
- Backup and restore.
- Periodic review.

## 5. Non-Functional Requirements

| ID | Requirement |
|----|-------------|
| NFR-01 | Code follows Dart naming conventions and passes `flutter analyze` without issues. |
| NFR-02 | Business logic is separated from UI. |
| NFR-03 | Reusable widgets are placed in `shared/widgets` or the owning feature. |
| NFR-04 | Changing language or theme updates the UI immediately without restart. |
| NFR-05 | All user-visible strings come from ARB files. |
| NFR-06 | The app works fully offline. |

## 6. Phase 1 Acceptance Criteria
1. `flutter pub get`, `flutter analyze` and `flutter test` complete without errors.
2. The Android debug build succeeds.
3. Language and theme switching work and survive an app restart.
4. Arabic renders RTL and English renders LTR.
5. The dashboard is shown with placeholder data and all four navigation destinations are reachable.

## 7. Out of Scope for Phases 1–6
Subtasks, recurring tasks, backup/restore, authentication, Firebase, working notifications and any network features.
