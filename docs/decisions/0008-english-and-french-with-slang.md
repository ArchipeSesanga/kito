# 8. English and French with slang

**Decision:** The app is in English (default) and French. All its text is in
two JSON files in `app/lib/i18n`, and the `slang` package turns them into
typed Dart code (`t.add.title`). The generated code is committed, because CI
does not run the generator for it.
- The first time, the app follows the phone: French on a French phone,
  otherwise English. After that, the choice made on the Account screen wins.
- The choice is kept in `shared_preferences`, so it survives a restart and
  logging out.
- The API still answers in English. The app picks its own message from the
  status code, and only shows the API's text when it has nothing better.
- Names, App IDs and times are passed in. They are never in the text files.

**Options weighed:**
- slang (chosen): all the text is in one place, a missing or misspelled key
  fails the build, and values are real named parameters.
- Flutter's own ARB files: no extra package, but longer to write and each
  text needs a `BuildContext`, which our providers do not have.
- easy_localization: simple, but keys are plain strings, so a typing
  mistake only shows when someone opens that screen.
- GetX: it also brings its own state and navigation. We already use
  Riverpod and go_router for those.
- Saving the choice in Drift: that database is deleted on logout. The
  language belongs to the phone and is not personal data, so it does not
  need to be encrypted or deleted.

**Cost:** every new text needs both languages, and `dart run slang` must be
run again after each change to the JSON. Messages that staff write, and
class and crèche names, are shown as they were typed.
