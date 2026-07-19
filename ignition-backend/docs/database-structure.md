# Ignition Backend Database Structure

This document defines the MySQL table structure based on the current `ignition-admin` UI and the requested booking rules.

## Scope Covered

- Branches CRUD
- Users CRUD with block/unblock
- Staff accounts CRUD with enable/disable (`super_admin`, `manager`)
- Multiple branch assignments for both users and staff accounts
- Bookings with status flow (`pending`, `approved`, `rejected`, `cancelled`)
- Manager can create bookings for registered users or visitors
- Booking slots fixed to 1 hour and generated from global working hours + branch working days
- Single booking space per branch (no room table/room column)
- Settings for max booking hours and max bookings per user per month

## Core Tables

### `branches`

Stores branch master data. Time configuration is global in `system_settings`.

| Column | Type | Notes |
|---|---|---|
| id | BIGINT UNSIGNED PK AUTO_INCREMENT | Primary key |
| name | VARCHAR(120) UNIQUE NOT NULL | Branch name shown in UI |
| is_active | TINYINT(1) NOT NULL DEFAULT 1 | Soft active state |
| created_at | DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP | Audit |
| updated_at | DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP | Audit |

### `branch_working_days`

Controls which weekdays are open for each branch (Mon-Sun).

| Column | Type | Notes |
|---|---|---|
| id | BIGINT UNSIGNED PK AUTO_INCREMENT | Primary key |
| branch_id | BIGINT UNSIGNED NOT NULL FK -> branches.id | Branch |
| weekday | TINYINT UNSIGNED NOT NULL | 1=Mon ... 7=Sun |
| is_open | TINYINT(1) NOT NULL DEFAULT 1 | Open/closed flag |
| created_at | DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP | Audit |
| updated_at | DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP | Audit |

**Unique constraint:** `(branch_id, weekday)`

### `users`

Represents member users from the UI (can be blocked).

| Column | Type | Notes |
|---|---|---|
| id | BIGINT UNSIGNED PK AUTO_INCREMENT | Primary key |
| full_name | VARCHAR(120) NOT NULL | User name |
| email | VARCHAR(190) UNIQUE NOT NULL | Login/contact |
| password_hash | VARCHAR(255) NOT NULL | BCrypt hash |
| is_blocked | TINYINT(1) NOT NULL DEFAULT 0 | Block/unblock |
| created_at | DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP | Audit |
| updated_at | DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP | Audit |

### `staff_accounts` (recommended)

Represents backend staff logins in one table (future-proof), including managers and super admins.

| Column | Type | Notes |
|---|---|---|
| id | BIGINT UNSIGNED PK AUTO_INCREMENT | Primary key |
| full_name | VARCHAR(120) NOT NULL | Staff name |
| email | VARCHAR(190) UNIQUE NOT NULL | Login/contact |
| password_hash | VARCHAR(255) NOT NULL | BCrypt hash |
| role | ENUM('super_admin','manager') NOT NULL | Staff role |
| is_disabled | TINYINT(1) NOT NULL DEFAULT 0 | Enable/disable |
| created_at | DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP | Audit |
| updated_at | DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP | Audit |

## Multi-Branch Assignment Tables

Use mapping tables so one user or staff account can be assigned to many branches.

### `user_branches`

| Column | Type | Notes |
|---|---|---|
| id | BIGINT UNSIGNED PK AUTO_INCREMENT | Primary key |
| user_id | BIGINT UNSIGNED NOT NULL FK -> users.id | User |
| branch_id | BIGINT UNSIGNED NOT NULL FK -> branches.id | Branch |
| created_at | DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP | Audit |

**Unique constraint:** `(user_id, branch_id)`

### `staff_branches`

| Column | Type | Notes |
|---|---|---|
| id | BIGINT UNSIGNED PK AUTO_INCREMENT | Primary key |
| staff_account_id | BIGINT UNSIGNED NOT NULL FK -> staff_accounts.id | Staff account |
| branch_id | BIGINT UNSIGNED NOT NULL FK -> branches.id | Branch |
| created_at | DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP | Audit |

**Unique constraint:** `(staff_account_id, branch_id)`

## Booking Tables

### `bookings`

Stores all bookings, including manager-created bookings and visitor bookings.

| Column | Type | Notes |
|---|---|---|
| id | BIGINT UNSIGNED PK AUTO_INCREMENT | Primary key |
| branch_id | BIGINT UNSIGNED NOT NULL FK -> branches.id | Selected branch |
| booking_date | DATE NOT NULL | Booking calendar date |
| start_time | TIME NOT NULL | Slot start |
| end_time | TIME NOT NULL | Slot end (= start + 1h for single-slot booking) |
| duration_minutes | SMALLINT UNSIGNED NOT NULL DEFAULT 60 | Fixed slot length support |
| status | ENUM('pending','approved','rejected','cancelled') NOT NULL DEFAULT 'pending' | UI statuses |
| user_id | BIGINT UNSIGNED NULL FK -> users.id | Null for visitor booking |
| visitor_name | VARCHAR(120) NULL | Required when user_id is null |
| visitor_email | VARCHAR(190) NULL | Optional visitor email |
| booked_by_staff_account_id | BIGINT UNSIGNED NULL FK -> staff_accounts.id | Staff account who created booking |
| created_by_type | ENUM('super_admin','manager','system') NOT NULL DEFAULT 'super_admin' | Audit source type |
| notes | VARCHAR(500) NULL | Optional note |
| created_at | DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP | Audit |
| updated_at | DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP | Audit |

**Recommended uniqueness for conflict prevention:** `(branch_id, booking_date, start_time)`

**Required check constraint (identity rule):**

```sql
CHECK (
  user_id IS NOT NULL
  OR (visitor_name IS NOT NULL AND TRIM(visitor_name) <> '')
)
```

### `booking_status_history` (optional but recommended)

Tracks status transitions for auditability.

| Column | Type | Notes |
|---|---|---|
| id | BIGINT UNSIGNED PK AUTO_INCREMENT | Primary key |
| booking_id | BIGINT UNSIGNED NOT NULL FK -> bookings.id | Booking |
| from_status | ENUM('pending','approved','rejected','cancelled') NULL | Previous state |
| to_status | ENUM('pending','approved','rejected','cancelled') NOT NULL | New state |
| changed_by_type | ENUM('super_admin','manager','system') NOT NULL | Who changed |
| changed_by_id | BIGINT UNSIGNED NULL | Staff account id |
| created_at | DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP | Audit |

## Settings Tables

### `system_settings`

Global defaults shown in Settings UI.

| Column | Type | Notes |
|---|---|---|
| id | BIGINT UNSIGNED PK AUTO_INCREMENT | Primary key |
| max_booking_hours | SMALLINT UNSIGNED NOT NULL DEFAULT 4 | From settings page |
| max_bookings_per_user_month | SMALLINT UNSIGNED NOT NULL DEFAULT 3 | From settings page |
| default_opens_at | TIME NOT NULL DEFAULT '09:00:00' | Default branch open |
| default_closes_at | TIME NOT NULL DEFAULT '00:00:00' | Default branch close (12:00 AM / midnight) |
| created_at | DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP | Audit |
| updated_at | DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP | Audit |

## Booking Rules to Enforce in Backend

1. Slot unit is always **60 minutes**.
2. Allowed slots are generated from `system_settings.default_opens_at` to `system_settings.default_closes_at` in 1-hour intervals.
3. **Midnight boundary rule:** if `default_closes_at = '00:00:00'` (12:00 AM), treat close boundary as next day at midnight.
   - Example: open `09:00`, close `00:00` -> valid slots are `09:00` through `23:00`.
   - Last allowed slot ends exactly at `00:00` next day.
4. Booking date must be on an open day in `branch_working_days`.
5. `start_time` and `end_time` must fit within global hours from `system_settings`.
6. No overlap in same branch + date + start slot.
7. Blocked users cannot create bookings.
8. Disabled staff accounts cannot create bookings.
9. Booking identity constraint: either `user_id` exists OR `visitor_name` exists (not both empty).
10. Manager can book:
   - for a registered user (`user_id` set), or
   - for a visitor (`user_id` null, `visitor_name` required).
11. Monthly booking cap per user comes from `system_settings.max_bookings_per_user_month`.

## Minimal Index Plan

- `bookings`: `(branch_id, booking_date, start_time)`, `(user_id, booking_date)`, `(status)`
- `user_branches`: `(user_id, branch_id)` unique
- `staff_branches`: `(staff_account_id, branch_id)` unique
- `branch_working_days`: `(branch_id, weekday)` unique

## API Mapping From Current UI

- Branches page -> `branches`, `branch_working_days`
- Users page -> `users`, `user_branches`
- Managers page -> `staff_accounts` (role=`manager`), `staff_branches`
- Bookings page + Add Booking modal -> `bookings`, `booking_status_history`
- Settings page -> `system_settings`
