---
name: write-flutter-tests
description: >-
  Use this skill when writing or updating unit tests, blocTest suites, widget tests,
  or UI test scenarios for TicketShell features according to FLUTTER_STANDARDS.md section 8.
---

# Write Flutter Tests (TicketShell)

Follow these steps when adding tests for a feature.

## 1. Unit Tests (`test/unit/<feature>/`)
- **UseCase tests (`<action>_usecase_test.dart`)**:
  - Mock `XxxRepository` using `mocktail` (never `mockito`).
  - Test both `Success` and `Failure` (`AppException`) paths.
- **Bloc / Cubit tests (`br_<group>_test.dart`)**:
  - Use `blocTest<XxxCubit, XxxState>` from `bloc_test`.
  - Inject mocked `UseCase`s via constructor; never read the Cubit/Bloc implementation body when generating tests from specs.
  - Prefix test descriptions with the business rule ID: `'BR-XXX-001 · <description>'`.
  - Include at least 1 negative/failure case per business rule.
  - If any test touches `getIt`, call `tearDown(() => getIt.reset())`.
- **Model contract tests (`contract_<api>_test.dart`)**:
  - Load raw JSON fixtures from `test/fixtures/<feature>/<api>_ok.json` and `<api>_error.json`.
  - Verify `fromJson` / `toJson` round-trip.

## 2. Widget Tests (`test/widget/<feature>/`)
- Name files `ac_<number>_<slug>_test.dart` or `edge_<slug>_test.dart`.
- Prefix test descriptions with `'AC-XX · <description>'`.
- Pump screens via `tester.pumpApp(view, bloc: mockCubit)` from `test/helpers/pump_app.dart` (using `MockBloc` / `MockCubit` from `bloc_test`).
- Locate interactive widgets using `<Feature>Keys.*` (never raw `Key('...')`).
- Assert disabled buttons via `onPressed == null` (never assert colors, spacing, or visual styling).

## 3. UI Test Scenarios (`ui_test/<feature>/`)
- Create `<flow>.md` mapping each step in `<Feature>Flows` to: `Step | Action | Key | Assertion`.

## 4. Mandatory Red Check & Verification
1. Temporarily break a rule in local code and run `flutter test <test_file>` to confirm the `BR-*` test fails on the right assertion, then revert.
2. Run `flutter test` and `dart analyze test/` to confirm all tests pass cleanly.
