# Dart import conventions

- Use `package:student_card_mobile/...` imports; avoid relative imports.
- Import app-facing feature APIs through `lib/features/<feature>/<feature>_feature.dart`.
- Keep implementation-to-implementation imports pointed at the specific file.
- Add an export to a feature barrel only when the app shell or another feature
  needs that API. Do not export the entire feature implementation.
- Keep feature barrels inside `lib/features/<feature>/`; this app does not need
  a separate `lib/src` tree or a single application-wide barrel.
