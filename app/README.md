# Kito app

The phone app for Kito, which crèches use to record who arrived, who left, and **who collected each child**.

Built with Flutter, Riverpod (with code generation), Drift (an encrypted database on the phone) and Firebase Auth.
It talks to the [Kito API](../api/README.md).

## Log in to the demo

These steps are for the **Kito** app (the `prod` flavor), which uses the live demo API.
To install it, see [Run the production app](#run-the-production-app).

**As a teacher:** tap **Login** on the first screen and use the demo account:

| Email | Password |
|---|---|
| `teacher@kito.test` | `Pass123!` |

You then see the teacher screens: Register, Scan, Manage and Account.
Everyone shares this account, so please don't enter real names or details.

**As a normal user:** create your own account.

1. Tap **Sign up** on the first screen.
2. Fill in your full name, an App ID (a unique handle, like `thandi1`), your email and a password.
   You can also use **Continue with Google**.
3. Tap **Sign up**. You see the parent screens, and **My children** shows your App ID.

To see a child on your account, log in as the teacher, open **Manage**, tap the new user and choose
**Add child for this user**. Then log back in to your own account.

## Who sees what

What you see depends on your roles at the crèche (from `GET /api/v1/me`):

| You are | You see |
|---|---|
| **Signed up, not linked yet** | The parent screens, so you can collect children for others. **My children** shows your App ID to give to your crèche |
| **Parent** | Home (codes to fetch, my children, requests), Add delegate, Messages (from Kito, with a badge for unread ones), Account |
| **Teacher** (Practitioner) | Register, Scan, Manage, Account |
| **Admin** | The teacher screens, plus "Make staff" and "Remove staff" in Manage |

Someone who is both a parent and a teacher can switch between the two views on the Account screen.
This only changes which screens are shown: the API checks every role itself.

| Word | Meaning |
|---|---|
| **Delegate** | Someone a parent trusts to fetch their child. The API calls them a **collector**. |
| **App ID** | A unique handle like `@thandi1`. The crèche uses it to find you. |
| **Pickup code** | A QR code that lets one person fetch one child, on one day, between two times. Works once. |
| **Release** | The record that the teacher handed the child over. |
| **Sync** | The teacher's phone downloading the children and the cancelled codes. |
| **Outbox** | Check-ins, check-outs and releases waiting on the phone until there is signal. |

## Run it on your machine

You need:

- **Flutter 3.47.9** (Dart 3.13.7). The exact version is set in [pubspec.yaml](pubspec.yaml).
  Check with `flutter --version`.
- **The Kito API running** on `http://localhost:5017`. Follow [api/README.md](../api/README.md) first.
- **Access to the Firebase project** `kito-dev-2d11e`. Ask a teammate to add you.
- An **Android** emulator, or an Android phone on a USB cable. (iPhone isn't set up yet: see the table in step 5.)

Run everything below from this `app/` folder.

### 1. Get the packages

```bash
flutter pub get
```

### 2. Add the Firebase files

These are **not in git**, so each developer makes their own. Install the FlutterFire tool once, then:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=kito-dev-2d11e
```

Choose Android and iOS. This creates three files, all ignored by git:

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`

**Google sign-in on Android** also needs your debug key in Firebase. Print its SHA-1 and SHA-256:

```bash
keytool -list -v -alias androiddebugkey -keystore ~/.android/debug.keystore -storepass android
```

Add both to the `com.kito.kito.dev` app in the Firebase project settings, then run `flutterfire configure` again.

### 3. Add the pickup code key

The teacher's phone checks pickup codes **without signal**. The API signs each code with a private key,
and the app checks it with the matching **public** key in `assets/keys/pickup_public.pem`
(see [decision 3](../docs/decisions/0003-offline-pickup-code-check.md)).
The file is ignored by git, and it must match the private key **your** API uses.

The easiest way is to make both at once. From the `api/` folder:

```bash
openssl ecparam -name prime256v1 -genkey -noout -out pickup_private.pem

# The private half goes to the API (in user secrets, outside the repository)
dotnet user-secrets set "PickupCodes:PrivateKeyPem" "$(cat pickup_private.pem)" --project Kito.Api

# The public half goes to the app
openssl ec -in pickup_private.pem -pubout -out ../app/assets/keys/pickup_public.pem

rm pickup_private.pem   # don't keep the private key lying around
```

This replaces the key from the API's setup step. Restart the API afterwards.
Without this file every scanned code shows "This phone cannot check codes".

### 4. Generate the code

Riverpod providers, Drift tables and freezed classes are generated:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 5. Run

```bash
flutter run --flavor dev
```

In VS Code, pick **Kito dev** in the Run and Debug panel. The `dev` flavor talks to `http://localhost:5017`
and shows as "Kito Dev" on the phone.

**Where the API is, seen from the device:**

| Device | What to do |
|---|---|
| Android emulator or Android phone on USB | Run `adb reverse tcp:5017 tcp:5017` once each time the device starts, so `localhost` on the phone reaches your computer. |
| iPhone or iPhone simulator | Not set up yet. The Xcode project has no `dev` scheme, so `--flavor dev` fails, and without a flavor the app uses the live Azure API set in [lib/main.dart](lib/main.dart). |

## Run the production app

The `prod` flavor talks to the live API on Azure and shows as "Kito" on the phone, next to "Kito Dev".
It needs no local API and no `adb reverse`. **What you change here is real data.**

| | `dev` | `prod` |
|---|---|---|
| API | `http://localhost:5017` | The Azure address in [lib/main.dart](lib/main.dart) |
| Database | Docker on your computer, with sample data | Neon, with no sample data |
| Android app ID | `com.kito.kito.dev` | `com.kito.kito` |
| Pickup code key | Matches your local API | Matches the API on Azure |
| Firebase project | `kito-dev-2d11e` | `kito-dev-2d11e` (the same one, for now) |

**1. Check the API is up.** This should answer `{"status":"ok"}` (it does not check the database):

```bash
curl https://kito-api-archipe-a7htbyajcpgpb9db.southafricanorth-01.azurewebsites.net/api/v1/health
```

**2. Use the production public key.** Both flavors read the same file, `assets/keys/pickup_public.pem`, so swap it
before you build. It must match the private key set on Azure as `PickupCodes__PrivateKeyPem`. From the `app/` folder:

```bash
cp <path to the production public key> assets/keys/pickup_public.pem
```

To go back to local development, see [assets/keys/README.md](assets/keys/README.md).
With the wrong key, every scanned code is refused.

**3. Run it, or build an APK to share:**

```bash
flutter run --flavor prod
flutter build apk --flavor prod --release   # makes build/app/outputs/flutter-apk/app-prod-release.apk
```

In VS Code, pick **Kito prod** in the Run and Debug panel. The release build is signed with the keystore named in
`android/key.properties`. Neither file is in git, so ask a teammate for them.

**The API deploys itself:** a push to `main` that changes `api/` runs the tests, then deploys to Azure
(see [api.yml](../.github/workflows/api.yml)). New database migrations are **not** applied for you: run them on Neon by hand.

## Try it

The API's sample data gives you a crèche called **Kito**, a parent, a teacher, an admin (who is also a teacher),
two children and a collector. See "Log in and try the endpoints" in [api/README.md](../api/README.md) to set up
those Firebase users. Then log in to the app with their email and password.

A good first walk through:

1. **As the teacher:** open **Register** and pull down to sync. The children appear, sorted by class.
   Tap **Check in** on one.
2. **As the parent:** on **Home**, open **My children**, tap a child and create a pickup code for yourself.
3. **As the teacher:** open **Scan** and scan the QR code from the parent's phone. Tick "I have checked their ID"
   and tap **Confirm release**. On **Register**, the child is now "Gone home".
4. **Sign up a new user.** They see Home. **My children** says they're not linked yet and shows their App ID.
5. **As the teacher:** open **Manage**, tap the new user and choose **Add child for this user**.
   Back on the new user's phone, tap **Check again**: the child appears.

Steps 1 and 3 work with no signal too: try airplane mode. What was done offline uploads at the next sync.

## How it works

- **Offline first for teachers.** The register, check-ins and releases are saved in the phone's database first,
  then uploaded from the **outbox**. Every item has an id made on the phone, so sending it twice is safe.
  A release saves four things in one transaction: the used code, "gone home", the release and the check-out.
  Releases always upload before check-outs.
- **Pickup codes are checked on the phone.** The signature, the centre, the time window, the cancelled list and
  "already used on this phone". If the phone hasn't synced for 2 hours, every code is refused
  ([decision 4](../docs/decisions/0004-cancelled-after-sync.md)).
- **Manage needs signal.** Adding children and linking parents go straight to the API, never through the outbox.
  Without signal it says "This needs signal" and its buttons are off.
- **One crèche for now.** The centre id always comes from `GET /api/v1/me`, never from the app's code
  ([decision 6](../docs/decisions/0006-single-centre-kito.md)).
- **The database on the phone is encrypted.** It is deleted when you log out.

## Where things are

```
lib/
  main.dart              Start here: picks the API address for the flavor, starts Firebase
  core/
    kito_app.dart        The app itself (and switching off Android's back button)
    router/              Which screen shows for which address, and the bottom bars
    api/                 The HTTP client (adds the Firebase token), and reading its errors
    db/                  The phone's database: tables, encryption, and wiping it on log out
    language/            Choosing English or French, and remembering it
    theme/               The brand colours. Use these, never hex codes in widgets
    outbox/              What is waiting to upload, and sending it when there is signal
    helpers/             South African dates and times, ids made on the phone, the device id
    widgets/             Shared widgets: the app bar, the main button, text fields, initials
  Features/              One folder per area, each split into:
    <feature>/data/            Talking to the API and the phone's database (repositories)
    <feature>/domain/          Rules with no Flutter in them (like the pickup code check)
    <feature>/providers/       Riverpod providers and controllers
    <feature>/presentation/    Screens (views/) and their pieces (widgets/)
  i18n/                  All the app's text, in English and French
  api/generated/         The API client, made from api/openapi/v1.json. Don't edit by hand
test/
  helpers/               Fakes for login, the camera, the API and sample data. Reuse these
  core/, features/       Tests, in the same folders as the code
assets/
  kitoLogo/              The logo in every size (see kito-logo-guide.md)
  keys/                  pickup_public.pem (step 3)
```

| Area | Folder |
|---|---|
| Login and sign up | `Features/auth` |
| Account, switching view | `Features/account` |
| Parent's Home tabs, "Not linked yet" | `Features/home`, `Features/collectors`, `Features/PickupCode` |
| Add delegate | `Features/add` |
| Messages from Kito | `Features/messages` (staff write them in `Features/manage`) |
| Register and sync | `Features/register` |
| The outbox | `core/outbox` |
| Scanning a code | `Features/qr` (camera), `Features/pickup` (check, result, release) |
| Manage (users and families) | `Features/manage` |

## Rules to keep

- **The screens are not the security.** The active view and admin-only buttons only hide things.
  The API decides who may do what.
- **Only repositories touch the API and the database.** Screens and providers go through the one in the feature's
  `data/`. Screens read errors with `core/api/api_error.dart`.
- **Read the repository before you wait for the network.** It holds the database of the person who is signed in
  now, so a late answer can't be saved for the next one.
- **No names, emails or tokens in logs.** Only ids, and the error's type. This is children's data (POPIA).
- **Store times in UTC, show them in South African time** (`saClock`, `saDate` in `core/helpers/sa_time.dart`).
- **Ids for uploads are made on the phone** (`newId()`), and kept when retrying.
- **Colours come from `core/theme/app_colors.dart`.** Orange (`sparkOrange`) is for shapes and badges, never for text on white.
- **Comments in plain English**, so anyone on the team can follow the code.

## Common tasks

**Run the checks** (do this before every commit):

```bash
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

`flutter analyze` lists many "info" lines inside `lib/api/generated/`. They come from the generator and
can be ignored. Anything elsewhere should be fixed.

**The API changed** (a new endpoint or field). Update `api/openapi/v1.json` first (see the API README),
then make the client again:

```bash
dart run swagger_parser
```

The generated client expects enums (like `"CheckIn"` or `"Staff"`) as numbers, but the API sends words.
Where that matters, the app reads the answer by hand: see `sync_repository.dart` and `manage_repository.dart`.

**Add a provider:** write it with `@riverpod` and a `part '<file>.g.dart';` line, then run `build_runner`.
Providers that return Drift rows are written by hand (the generator can't read Drift's types):
see `register_providers.dart`.

**Change a table** in `lib/core/db/tables.dart`: raise `schemaVersion` in `app_database.dart` and add a step to
`migration`, so phones that already have the database get the change. Then run `build_runner`.

**Add or change text:** never type it in a widget. Add it to both `lib/i18n/strings.i18n.json` (English) and
`lib/i18n/strings_fr.i18n.json` (French), then make the code again and commit it with the JSON:

```bash
dart run slang
```

Use it as `t.<group>.<name>`. In a `build` method, start with `final t = context.t;` so the screen changes when
the language does. Values like names and times are passed in: `"Until {time}"` becomes `t.home.until(time: ...)`.

**Add a screen:** add a route in `lib/core/router/app_router.dart`. A route inside a tab's branch keeps the
bottom bar. A new teacher tab also needs a `NavigationDestination` in `app_shell.dart`, and its address in
`onTeacherScreen` in the router.

**Write a test:** copy one near what you're testing. Screens use `pumpScreen` / `usePhone` from
`test/helpers/screen.dart` and replace providers with fakes. Database tests use `NativeDatabase.memory()`.

## When something goes wrong

| You see | Likely cause |
|---|---|
| `firebase_options.dart` not found, or `No Firebase App` | Step 2 was skipped. |
| `Target of URI hasn't been generated` (`.g.dart`) | Run `build_runner` (step 4). |
| Login works, then everything fails to load | The API isn't running, or (Android) `adb reverse` wasn't run. |
| `Cleartext HTTP traffic not permitted` (Android) | Newer Android blocks plain `http://`. Allow it for debug builds only (a network security config in `android/app/src/debug/`). |
| `--flavor dev` fails on iOS: no custom schemes | iOS flavors aren't set up yet. Use Android. |
| "You're not linked to a crèche yet" | Correct for a new user. A teacher adds a child for them in Manage. |
| Every scan says "This phone cannot check codes" | `assets/keys/pickup_public.pem` is missing (step 3). |
| Every scan says "Do not release": not a genuine code | The app's public key doesn't match the API's private key. Redo step 3. |
| Every scan says it hasn't synced recently | Sync on the Register tab. Codes are refused after 2 hours without a sync. |
| "This needs signal" in Manage | The phone can't reach the API. Tap **Try again** when back online. |
| A new child isn't in the Register | Pull down on Register to sync. |

## Not built yet

- **Messages** go one way: nobody can answer, and there are no push notifications yet.
- **Scan enrolment form** on Register is a disabled button.
- **Typed backup codes** (KT-...) can't be checked yet, so "Enter code manually" is commented out on the Scan tab:
  the teacher must scan the QR code, or phone the parent.
- **The `prod` flavor** uses the live API on Azure, but still logs in through the dev Firebase project (`kito-dev-2d11e`).
- **iOS flavors.** The `dev` and `prod` schemes exist only for Android.
- **CI doesn't make the Firebase files**, so the App check on GitHub fails at `flutter analyze` (`firebase_options.dart` not found).
  It needs them added as GitHub secrets and written to disk before that step.
