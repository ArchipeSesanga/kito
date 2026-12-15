# Kito API

The backend for Kito, an app crèches use to record who arrived, who left, and **who collected each child**.

Built with ASP.NET Core (.NET 10), PostgreSQL and Firebase Auth.

## How it works

| Word | Meaning |
|---|---|
| **Centre** | A crèche. |
| **Parent** | Has one or more children at a centre. |
| **Practitioner** | A teacher at a centre. |
| **Admin** | Runs a centre: also makes and removes teachers. |
| **Collector** | Someone a parent trusts to fetch their child. |
| **Pickup code** | A parent's permission to collect one child, on one day, between two times. Works once. |
| **Release** | The record that the child was handed over. |

A normal day:

1. A teacher's phone **syncs** (downloads the children and the cancelled codes).
2. Children arrive. The teacher checks them in (**attendance events**).
3. A parent creates a **pickup code** and shows it, or sends it to a collector.
4. The teacher scans it and hands the child over. The phone uploads a **release**.

The teacher's phone must work **without signal**, so:

- Uploads are **safe to repeat**. The phone makes each id, so a resend is not saved twice.
- The QR code is **signed** by the API, so the phone can check it offline.
- The database, not the code, guarantees a pickup code is **used only once**.

## Run it on your machine

You need:

- [.NET SDK 10.0.400](https://dotnet.microsoft.com/download/dotnet/10.0) (the version is set in [global.json](global.json))
- [Docker](https://www.docker.com/products/docker-desktop/), running
- `openssl` (already on macOS and Linux; on Windows use Git Bash)

### 1. Start the database

From the **repository root** (the folder above this one):

```bash
cp .env.example .env        # then change the password if you like
docker compose up -d
```

### 2. Add your secrets

From the **`api/` folder**. These are stored outside the repository, so they can't be committed.

```bash
# Use the same values as in .env. The database is on port 5433.
dotnet user-secrets set "ConnectionStrings:DefaultConnection" \
  "Host=localhost;Port=5433;Database=kito;Username=kito;Password=change-me-locally" \
  --project Kito.Api

# A private key for signing pickup codes (makes a new one just for you)
dotnet user-secrets set "PickupCodes:PrivateKeyPem" \
  "$(openssl ecparam -name prime256v1 -genkey -noout)" \
  --project Kito.Api
```

### 3. Run

```bash
dotnet run --project Kito.Api
```

The first run creates the database tables. Then open:

- **http://localhost:5017/scalar** to read and try every endpoint
- http://localhost:5017/api/v1/health to check it is up

Scalar and the automatic table creation only happen in Development, which is what `dotnet run` uses here.

## Log in and try the endpoints

Everything except health needs a **Firebase ID token**. The API only checks tokens; Firebase creates them.
The Firebase project is set in [appsettings.Development.json](Kito.Api/appsettings.Development.json).

**Get test users.** In the Firebase console, turn on Email/Password sign-in and add two users
(a parent and a teacher), and a third for yourself as admin if you like. Ask a teammate for access to the project if you don't have it.

**Get sample data.** Give the API their Firebase **User UIDs**, then reset the database so it fills again:

```bash
# in api/
dotnet user-secrets set "DevSeed:ParentUid"  "<parent's User UID>"  --project Kito.Api
dotnet user-secrets set "DevSeed:TeacherUid" "<teacher's User UID>" --project Kito.Api
# Optional: an admin who is also a teacher at Kito
dotnet user-secrets set "DevSeed:AdminUid"   "<admin's User UID>"   --project Kito.Api

# in the repository root. WARNING: this deletes your local database
docker compose down -v && docker compose up -d
```

Run the API again. You now have a crèche called **Kito** with a teacher, a parent, two children and one collector.

**Get a token** (it lasts one hour). The Web API key is in the Firebase console under Project settings.

```bash
curl "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=<WEB_API_KEY>" \
  -H "Content-Type: application/json" \
  -d '{"email":"<email>","password":"<password>","returnSecureToken":true}'
```

Copy `idToken` from the answer. In Scalar, paste it into the **Authentication** box.
You can also use [api.http](Kito.Api/api.http) from your editor.

## Endpoints

All paths start with `/api/v1`. Scalar has the full details.

| Method and path | Who | What it does |
|---|---|---|
| `GET /health` | anyone | Is the API running? |
| `POST /me` | logged in | Create my account (first login). You belong to no centre until a crèche adds you |
| `GET /me` | logged in | My profile |
| `GET /messages` | logged in | Messages Kito sent me, newest first |
| `POST /messages/read` | logged in | Mark some of them as read |
| `GET /collectors` | parent | List my collectors |
| `POST /collectors/lookup` | parent | Find a Kito user by exact email or App ID (10 a minute) |
| `POST /collectors` | parent | Add a collector |
| `DELETE /collectors/{id}` | parent | Remove one, and cancel their unused codes |
| `GET /collector-requests` | logged in | Requests sent to me |
| `POST /collector-requests/{id}/accept` or `/decline` | invited user | Answer a request |
| `POST /pickup-codes` | parent | Create a pickup code |
| `POST /pickup-codes/{id}/cancel` | parent | Cancel it |
| `GET /pickup-codes/mine` | parent or collector | The codes you can still use |
| `GET /children/{id}` | parent, teacher or admin | A child's class and last 30 days of attendance. Teachers don't see fees |
| `GET /centres/{centreId}/sync` | teacher | Download the centre for offline use |
| `GET /centres/{centreId}/cancelled-pickup-codes` | teacher | Cancelled codes only |
| `POST /attendance-events` | teacher | Upload check-ins and check-outs |
| `POST /releases` | teacher | Upload who was collected |
| `GET /centres/{centreId}/users?search=&filter=&page=` | teacher or admin | Everyone with an account, 50 a page. Names and App IDs only |
| `POST /centres/{centreId}/children` | teacher or admin | Add a child and their parent (safe to repeat) |
| `POST /centres/{centreId}/children/{childId}/parents` | teacher or admin | Link another parent |
| `DELETE /centres/{centreId}/parents/{userId}` | teacher or admin | Remove a parent from the centre. The children stay |
| `GET /centres/{centreId}/families` | teacher or admin | Parents with their children |
| `GET /centres/{centreId}/classes` | teacher or admin | The centre's classes |
| `POST /centres/{centreId}/messages` | teacher or admin | Send one person a message from Kito (safe to repeat) |
| `POST /centres/{centreId}/staff` | admin | Make someone a teacher |
| `DELETE /centres/{centreId}/staff/{userId}` | admin | Remove a teacher (not yourself) |

## Not built yet

- **A collector can step down.** After accepting, a collector can't withdraw. Only the parent can remove them.

## Where things are

The code is split into four layers (Clean Architecture). Dependencies only point inwards:

```
Api  ->  Application  ->  Domain
 |            ^
 +-->  Infrastructure
```

```
Kito.Domain/          The tables, one class each, and rules that need nothing else (SA time, today's status)
Kito.Application/     What the app does. No web or database code.
  Services/           The use cases, one class per area: who may do what, and what happens
  Abstractions/       What the use cases need from outside (repositories, code signer)
  Contracts/          What goes in and comes out (JSON shapes)
  Common/             The result type: ok, not found, invalid or conflict
Kito.Infrastructure/  The outside world
  Persistence/        Database setup, repositories (all queries), sample data
    Migrations/       Generated database changes (don't edit by hand)
  PickupCodes/        Signs the QR code
Kito.Api/             HTTP only
  Program.cs          Start here: setup and the request pipeline
  Controllers/        The endpoints: call a use case, turn the result into a response
  Middleware/         Adds a tracking number to every request
  ApiDocs/            Intro text and login box for Scalar
  Common/             Rate limits
Kito.Api.Tests/       Tests, including ones that fail if a layer depends on the wrong thing
openapi/v1.json       Saved copy of the API description
```

Why some things are built this way: [docs/decisions](../docs/decisions).

## Rules to keep

- **404, never 403.** If something isn't yours, act as if it doesn't exist.
- **Who you are comes from the token**, never from the request body.
- **Store times in UTC.** Use `SaTime` when "today" or a clock time matters.
- **No names in logs, only ids.** This is children's data (POPIA).

## Common tasks

Run these from `api/`.

**Run the tests** (Docker must be running; they use their own throwaway database):

```bash
dotnet test Kito.slnx
```

**You changed an endpoint or a `///` comment** and `OpenApiDriftTests` fails. Update the saved
description and commit it:

```bash
UPDATE_OPENAPI=1 dotnet test Kito.slnx
```

**You changed a class in `Kito.Domain/`**, so add a migration:

```bash
dotnet tool restore
dotnet ef migrations add <Name> --project Kito.Infrastructure --startup-project Kito.Api \
  --output-dir Persistence/Migrations
```

**Add an endpoint:** put the logic in a service in `Kito.Application/Services/` and any query in a
repository. The controller action only calls the service and returns `Respond(result)`.

**Document a new endpoint:** give the action a `/// <summary>` and `<response>` lines, and add
`[ProducesResponseType]`. Give a new controller a `[Description("...")]`.
Copy [SyncController.cs](Kito.Api/Controllers/SyncController.cs).

## When something goes wrong

Every response has an `X-Correlation-Id` header, and errors include it as `correlationId`.
Search the API's console output for it to find that request.

| You see | Likely cause |
|---|---|
| `The ConnectionString property has not been initialized` | Step 2 was skipped. |
| Can't connect to the database | Docker isn't running, or the password or port (5433) doesn't match `.env`. |
| `PickupCodes:PrivateKeyPem is not set` | The key in step 2 is missing. |
| `401` | No token, an expired token, or a token from another Firebase project. |
| `404` on your own data | No Kito account yet (`POST /me`), or this user isn't the child's parent or the centre's teacher. |
| `429` | More than 10 collector lookups in a minute. Wait, then try again. |
| `/scalar` gives 404 | The API isn't running in Development. |
| No sample data | Set the `DevSeed` secrets, then reset the database. |
| `Failed to determine the https port` | Harmless when running on http. |
