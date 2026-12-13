# AI use log

I used AI assistants (Claude in chat, and an AI coding agent in my editor) to plan,
explain and draft boilerplate code. I reviewed, ran and tested and refactor where necessary before committing.
This log lists what I asked for, what I kept, and what I rejected or corrected.

## What I asked for
- A plain-language summary of the brief and help choosing a project (chose Project 4, Little Steps / "Kito").
- Wireframes cleaned up from my paper sketches.
- A week plan, the repo/CI skeleton, Docker Compose, and step-by-step API setup.
- Drafts of controllers, tests and decision records.

## What I kept
- The order of work: hard problem and its tests before screens.
- Signed pickup codes (ES256) checked offline with a public key (decision 3).
- Client-generated ids + `ON CONFLICT DO NOTHING` so retries are saved once.
- The agent's warning that unverified emails could let someone link to a child.
  I kept it: only verified emails can be found or linked.
- The agent's warning that collector lookup had no rate limit. I added the
  built-in ASP.NET Core rate limiter (no new package).
- Backup codes of 6 characters instead of 4 (fewer clashes).

## Rejected or corrected (with reasons)

### 1. CI used the wrong solution file name
**Suggestion:** the GitHub Actions file ran `dotnet restore Kito.sln`.
**Problem:** CI failed with "Project file does not exist". .NET 10 creates `Kito.slnx`.
**What I did:** changed the workflow to `Kito.slnx`.


### 2. The server should create a check-out when a child is released
**Suggestion (coding agent):** when a release is saved, the API also creates a CheckOut event.
**Problem:** the phone also sends a CheckOut, so one pickup would create two check-outs.
That breaks "the server has every event once".
**What I did:** rejected it. The phone saves the Release and the CheckOut together in one
local transaction; the sync treats a release as "Gone home". The server never invents events.


### 3. Request record declared inside the controller
**Suggestion:** `AttendanceEventDto` written inside `AttendanceEventsController`.
**Problem:** harder to find and reuse, and the Flutter client is generated from these shapes.
**What I did:** moved all request/response records to their own files in a Contracts folder.


## Advice I chose not to follow (and why)
- **Keep one API project instead of Clean Architecture.** The AI advised against restructuring
  mid-week because of time. I chose Clean Architecture so the rules live outside the
  controllers and can be tested on their own; my existing tests proved nothing changed (decision 5).
- **`IKitoDbContext` instead of repositories.** I kept the agent's repository approach so the
  Application layer has no EF Core code; the cost is more files per query.
- **Use JWT login as taught.** I chose Firebase Auth instead; the API still checks tokens with
  JwtBearer as taught (decision 2).