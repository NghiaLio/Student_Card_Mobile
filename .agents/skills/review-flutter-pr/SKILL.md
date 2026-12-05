---
name: review-flutter-pr
description: >-
  Use this skill when reviewing Flutter code, diffs, or PRs in TicketShell
  against FLUTTER_STANDARDS.md and the 28-item Definition of Done checklist.
---

# Review Flutter PR (TicketShell)

Use this checklist to catch issues that static lint (`very_good_analysis` + `ticketshell_lints`) cannot verify automatically.

## 1. Run Automated Checks First
- Run `dart analyze` across changed files and verify 0 errors / 0 unintended warnings.
- Run `flutter test` on affected unit and widget tests.

## 2. Manual Review Checks (Beyond Static Lint)
1. **Meaningful Naming (Section 4)**:
   - Reject vague names (`handle`, `process`, `data1`, `temp2`, `usr`) or misleading booleans/names (e.g., `isLoading` storing an error string).
   - Verify Cubit public methods / Bloc events use approved business verbs.
2. **State & Side-Effects (Section 3, 21.2)**:
   - Verify `Bloc`/`Cubit` only emits immutable states and delegates dialogs/snackbars/navigation to `BlocListener` in the Page.
   - Verify `factory` constructors are pure and synchronous (no HTTP/I/O/Repository calls) and every branch has a unit test.
3. **DRY & Boy-Scout Rule (Section 6, 22.3)**:
   - Flag duplicated logic across >= 2 places unless they represent independent business concepts.
   - If the PR touches legacy `try/catch` or `throw` code in `UseCase`/`Repository`, require migrating it to `Result<T>`.
4. **Comment & Code Hygiene (Section 22.1, 22.2)**:
   - Reject commented-out code without an explicit reason + tracking ticket.
   - Verify `// TODO` includes owner name and specific action.
5. **Monitoring & Security (Section 10.1, 10.2, 14)**:
   - Verify main flows emit all 4 `AnalyticsService` milestones (`start`, `step`, `success`, `failure` with `duration_ms` and shared `flowId`) without PII in params.
   - If Sentry config changed: verify DSN uses `--dart-define`, `environment` and `release`+`dist` are set, and `beforeSend` scrubs PII.
   - Verify no new packages were added to `pubspec.yaml` without justification and lead approval.
6. **Test Traceability (Section 8.3–8.6)**:
   - Confirm every new `BR-*` and `AC-*` in the feature spec has corresponding tests and UI test scenarios.
