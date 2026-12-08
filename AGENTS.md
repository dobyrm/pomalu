# AGENTS.md

## Project

- This is `pomalu`, a Flutter app for planning OKRs and microsteps.
- Put application source code in `lib/` and tests in `test/`.
- Follow the Dart version specified in `pubspec.yaml` and use the dependencies already available. Do not add a dependency when Dart or the Flutter SDK can solve the problem.
- Inspect the existing code and follow its conventions before making changes. Do not add architecture layers, abstractions, or configuration preemptively; introduce them when complexity or reuse warrants them.

## Dart and Flutter Philosophy

- Write clear, concise, and consistent Dart code. Follow Effective Dart and use `dart format`.
- Build the UI from small, single-responsibility widgets. Use `const` where possible and prefer immutable data and `final`.
- Widgets handle presentation and interaction. Keep business logic out of `build` and avoid side effects there.
- Start with the simplest Flutter SDK option for local state. Extract state and logic into separate components when they are shared across screens, difficult to test, or make a widget unwieldy.
- As complexity grows, separate the UI from data access and isolate data sources by responsibility. Add a domain layer only for complex or reusable business rules.
- Preserve accessibility and correct UI behavior across screen sizes. Do not sacrifice semantics or clear loading, error, and empty states for visual simplicity.
- Do not add comments to code to explain its implementation. Prefer clear names and structure that make the code self-explanatory.

## Typing and Reliability

- Preserve sound null safety. Do not bypass it with `!`, `as`, or `dynamic` when an explicit check or a more precise type can solve the problem.
- Do not use `dynamic` or raw generic types (`List`, `Map`, or `Future` without type arguments). Specify collection and generic types explicitly, especially for empty collections and public APIs.
- Rely on type inference when the type is clear from context; add an explicit annotation when it removes ambiguity or protects an API boundary.
- Validate and convert data from networks, storage, or other untyped sources at the system boundary. Do not let untyped data spread through the application.
- Handle errors explicitly and preserve their meaning. Do not hide exceptions, return fabricated success values, or add broad `catch` blocks without a specific recovery strategy.
- Do not leave unused code, imports, or temporary analyzer workarounds. Do not disable lint rules locally unless necessary.

## Verification

Before completing changes to Dart or Flutter code, run:

```sh
dart format --output=none --set-exit-if-changed .
flutter analyze
```

If the repository contains a `test/` directory, also run `flutter test`. If there are no tests yet, report that instead of treating the missing directory as a successful test run.

No checks are required for documentation-only changes. If a command cannot be run or fails, report that; do not claim that the check passed.

## Official References

- [Flutter: Architecture recommendations](https://docs.flutter.dev/app-architecture/recommendations)
- [Flutter: Testing apps](https://docs.flutter.dev/testing/overview)
- [Dart: Effective Dart](https://dart.dev/effective-dart)
- [Dart: Type system](https://dart.dev/language/type-system)
- [Dart: Null safety](https://dart.dev/null-safety)
- [Dart: Analyzer and linter](https://dart.dev/tools/analysis)
