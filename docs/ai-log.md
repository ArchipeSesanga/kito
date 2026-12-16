# AI use log

I used AI assistants (Claude in chat, and an AI coding agent in my editor) to plan,
explain and draft boilerplate code. I reviewed, ran and tested and refactor where necessary before committing.

Also used it while debugging because it's faster to find an answer when getting an unkown error.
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


  ## Flutter screens (Sunday–Monday)

### What I asked for
- Advice on whether Riverpod needs code generation.
- A colour file for the brand palette.
- Names for the pickup QR screen and its widgets.
- A logo for Kito (three concepts, then a full logo kit).

### What I kept
- **Riverpod with codegen.** I asked if I could skip it. The AI pointed out the brief
  lists "Riverpod 3 with codegen" and I already run build_runner for Drift and freezed,
  so it costs almost nothing extra. I kept it.
- **Names that match the API:** `PickupCodeScreen`, `PickupQrCard`,
  `PickupScannerScreen`, `PickupResultScreen`. One word ("pickup code") everywhere.
- **The logo idea "The Gate"**: a doorway with the child (dot) safe inside.

### Rejected or corrected

#### 4. Colour file was over-engineered for what I needed
**Suggestion:** two layers: a private palette plus "meaning" names
(`primary`, `textSecondary`, `success`…).
**Problem:** I wanted one simple class of named colours I can call anywhere.
**What I did:** replaced it with `AppColors` holding named constants
(`gatePurple`, `night`, `sparkOrange`…). Widgets use names, never hex codes.

#### 5. Request card text didn't match how the API works
**My wireframe said:** "Emma is asking you to fetch [child]".
**Problem:** in my API a collector request is from a parent to become a trusted
collector. It is not about one child. Choosing the child happens later, with the pickup code.
**What I did:** card text is now "<Parent> wants to add you as a trusted collector".

#### 6. Logo colours
**Suggestion:** a teal colour for the logo and app.
**What I did:** rejected it and used the purple/orange palette I chose instead. The AI kept
one rule I agreed with: orange is for shapes and highlights only, never for normal text on
white (too hard to read).

#### 7. Screen name "DelegateQrScreen"
**Problem:** we renamed "delegate" to "collector" in the API, and parents can show
codes too. "QrScreen" alone would be confused with the teacher's scanner.
**What I did:** `PickupCodeScreen` for the collector, `PickupScannerScreen` for the teacher.

## Flutter: Sentry, release and app icon (Tuesday–Wednesday)

### What I asked for
- Help adding Sentry by hand, so I understand each part.
- A way to replace the Flutter logo with the Kito icon.
- How to share the APK through Firebase App Distribution.

### What I kept
- **A `beforeSend` scrubber** that turns the event into JSON, swaps known child
  names for `[child]`, keeps only the user id, and drops the request. If anything
  fails, the event is dropped instead of sent. Losing one crash report is
  better than leaking a child's name (POPIA).
- **Sentry settings that send less:** `sendDefaultPii = false`, no screenshots,
  no view hierarchy, tracing off.

### Rejected or corrected

#### 8. Sentry code pointed to files that did not exist yet
**Suggestion:** `main.dart` called `scrubSentryEvent(...)` and imported it from
`lib/core/monitoring/`.
**Problem:** the build failed: "scrubSentryEvent isn't defined". The files had never
been created, and my project has no `core/` folder.
**What I did:** created `lib/monitoring/sensitive_names.dart` and
`lib/monitoring/sentry_scrubber.dart` and fixed the import paths. Lesson: check
that every file the AI imports really exists in *my* project structure.

