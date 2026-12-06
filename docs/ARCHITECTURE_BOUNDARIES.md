# Presentation and logic boundaries

## Responsibilities

- Widgets own rendering, focus/controllers, platform UI interactions, dialogs,
  snackbars, and navigation. They may translate user input into a command, but
  should not construct domain models, calculate business results, or enforce
  business invariants.
- Cubits own screen state and application command orchestration. They must not
  import Flutter UI APIs, accept `BuildContext`, show dialogs/snackbars, or
  navigate. Repositories and storage abstractions are required dependencies;
  the composition root selects their concrete implementations.
- Domain logic is expressed as pure validators, calculators, and policies that
  can be tested without Flutter widgets.
- Repositories, data sources, serialization, and file/network persistence stay
  in the data layer and are injected through abstractions.

## Review checklist

- Does a widget calculate or validate something beyond presentation/input
  mechanics? Move it to a Cubit command or a pure domain component.
- Does a Cubit or domain/data component import `BuildContext`, Navigator, or
  dialog/snackbar APIs? Move that interaction to the presentation layer.
- Does a widget perform synchronous file checks or decode payload data during
  `build`? Prepare the data before rendering and let image widgets handle load
  failures.
- Are calculations shared by multiple screens? Keep one implementation in the
  domain/application layer and test it independently.
