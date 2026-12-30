# Data Isolation Test (Row Level Security)

## Setup
- Two test accounts: `user1@test.com` and `user2@test.com`
- user1 owns the course "Mobile Application Development" (COMP438)
  with the note "Widgets basics"
- user2 owns the course "Database Systems" (COMP333)
  with the note "Project submission"
- Method: Supabase SQL Editor, role set to `authenticated`
  with the tested user selected (role impersonation).

> Important: the default `postgres` role bypasses RLS.
> Every test below was run as `authenticated` with a specific user,
> otherwise the result proves nothing.

## Tests as user1

| # | Action | Expected | Actual |
|---|---|---|---|
| 1 | `select` all courses | Only COMP438 |  |
| 2 | `select` all notes | Only "Widgets basics" |  |
| 3 | `update` user2's course | 0 rows affected |  |
| 4 | `delete` user2's course | 0 rows affected |  |
| 5 | `insert` a course with user2's `user_id` | Error 42501 (RLS violation) |  |
| 6 | `insert` a note into user2's course | Error 42501 (RLS violation) |  |

## Tests as user2

| # | Action | Expected | Actual |
|---|---|---|---|
| 7 | `select` all courses | Only COMP333 |  |
| 8 | `select` all notes | Only "Project submission" |  |

## Test as anonymous (not logged in)

| # | Action | Expected | Actual |
|---|---|---|---|
| 9 | `select` all courses as `anon` | No rows (or permission denied) |  |

## Result
(Fill in after running the tests.)

