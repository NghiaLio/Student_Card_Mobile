---
name: create-flutter-feature
description: >-
  Use this skill when creating a new Flutter feature or module in TicketShell
  following Clean Architecture, Bloc/Cubit, get_it, go_router, and FLUTTER_STANDARDS.md.
---

# Create Flutter Feature (TicketShell)

Follow this procedure when scaffolding or implementing a new feature in `lib/features/<feature>/`.

## 1. Check Feature Prefix & Spec
- Derive `<prefix>` from the first letters of `<feature>` (snake_case), e.g., `create_order` -> `co`.
- Check existing `lib/features/*/analytics/*_keys.dart` and `lib/shared/*/analytics/*_keys.dart` to ensure `<prefix>` does not collide. If it collides, add the next letter of the first word.

## 2. Scaffold Feature Directory Structure
Create the standard folders under `lib/features/<feature>/`:
- `domain/entities/` (pure Dart entities)
- `domain/repositories/` (abstract repository interfaces with `///` dartdoc)
- `domain/usecases/` (1 class per file, `implements UseCase<T, Params>`, single `execute()` method returning `Future<Result<T>>`)
- `data/models/` (`@JsonSerializable()` DTOs, no `dynamic` fields, `toEntity()` mapper)
- `data/datasources/remote/` (`extends BaseRemoteDataSource`, uses `unwrap` / `unwrapList`)
- `data/datasources/local/` (optional Hive `Box` wrapper)
- `data/repositories/` (`extends BaseRepository implements XxxRepository`, uses `safeApiCall` / `safeCacheCall`)
- `di/<feature>_module.dart` (`abstract final class <Feature>Module` with `static void register(GetIt getIt)`)
- `analytics/<feature>_keys.dart` (`<Feature>Keys` with `<prefix>.<type>.<name>` constants)
- `analytics/<feature>_analytics.dart` (`<Feature>Analytics` with `<prefix>_<flow>` constants)
- `monitoring/<feature>_flows.dart` (`<Feature>Flows` with flow/step definitions)
- `presentation/bloc/` (`XxxCubit` or `XxxBloc` + `XxxEvent` + immutable `XxxState` extending `Equatable`)
- `presentation/pages/` (1 file per `Scaffold` screen, handles navigation/dialogs in `BlocListener`)
- `presentation/widgets/` (feature-private `StatelessWidget` classes; never `Widget _buildXxx()`)

## 3. Wire DI & Routing
1. Call `<Feature>Module.register(getIt);` in `lib/core/di/injection.dart`.
2. Add route constant to `lib/routes/app_routes.dart`.
3. Add `GoRoute` in `lib/routes/app_router.dart` wrapping the page with `BlocProvider(create: (_) => getIt<XxxCubit>(), child: const XxxPage())`.

## 4. Verify
- Run `dart analyze` (must pass `very_good_analysis` and `ticketshell_lints` with 0 errors).
- Ensure corresponding tests exist under `test/unit/<feature>/`, `test/widget/<feature>/`, and `ui_test/<feature>/`.
