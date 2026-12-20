# Data Isolation Test (Row Level Security)

## Setup
- Two test accounts: `user1@test.com` and `user2@test.com`
- user1 owns the course "Mobile Application Development" (COMP438)
  with the entry "Widgets basics"
- user2 owns the course "Database Systems" (COMP333)
  with the entry "Project submission"
- Method: Supabase SQL Editor, role set to `authenticated`
  with the tested user selected (role impersonation).

> Important: the default `postgres` role bypasses RLS.
> Every test below was run as `authenticated` with a specific user,
> otherwise the result proves nothing.

## Tests as user1

| # | Action | Expected | Actual |
|---|---|---|---|
| 1 | `select` all courses | Only COMP438 |1 row: Mobile Application Development (COMP438) |
| 2 | `select` all entries | Only "Widgets basics" | 1 row: Widgets basics (lectureNote) |
| 3 | `update` user2's course | 0 rows affected |  0 rows (Success. No rows returned) |
| 4 | `delete` user2's course | 0 rows affected |0 rows (Success. No rows returned) |
| 5 | `insert` a course with user2's `user_id` | Error 42501 (RLS violation) | Error 42501: new row violates row-level security policy for table "courses" |
| 6 | `insert` an entry into user2's course | Error 42501 (RLS violation) |Error 42501: new row violates row-level security policy for table "entries" |

## Tests as user2

| # | Action | Expected | Actual |
|---|---|---|---|
| 7 | `select` all courses | Only COMP333 | 1 row: Database Systems (COMP333) |
| 8 | `select` all entries | Only "Project submission" | 1 row: Project submission (importantDate) |

## Test as anonymous (not logged in)

| # | Action | Expected | Actual |
|---|---|---|---|
| 9 | `select` all courses as `anon` | No rows (or permission denied) | 0 rows (Success. No rows returned) |

## Result
Each authenticated user can only read and write their own courses and entries.
Cross-user updates and deletes affect 0 rows, cross-user inserts are rejected
with an RLS violation (42501), and anonymous visitors see no data.

