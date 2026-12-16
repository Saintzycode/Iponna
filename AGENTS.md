# Iponna — Agent Rules

## Git workflow (mandatory)

- **Never push directly to `main`.** Every change — feature, fix, refactor, docs, config, or chore — goes on its own branch and lands through a pull request.
- Start from an up-to-date `main`:

  ```bash
  git switch main && git pull
  git switch -c feat/<short-name>
  ```

- Branch names:
  - `feat/<short-name>` — new feature
  - `fix/<short-name>` — bug fix
  - `chore/<short-name>` — docs, tooling, dependencies, config, refactors
- Keep each branch focused on one change. Do not bundle unrelated edits.
- Commit on the branch, push the branch, and open a pull request into `main` using the GitHub MCP `create_pull_request` tool.
- Before opening the PR, run `flutter analyze` and `flutter test`. If Drift tables changed, regenerate with `dart run build_runner build --delete-conflicting-outputs` and commit the generated file.
- Merge only through the pull request. Never force-push or rewrite `main`.
- After the PR is merged, switch back to `main`, pull, and branch again for the next change.

## Project notes

- Flutter app; state lives in Riverpod providers under `lib/state/`, screens in `lib/screens/`, shared widgets in `lib/widgets/`.
- Persistence is local Drift/SQLite (`lib/state/app_database.dart`, `lib/state/drift_ledger_store.dart`); there is no backend and no network calls.
- Currency is Philippine pesos; format amounts with `formatPeso` from `lib/core/money.dart`.
- Theme tokens live in `lib/theme/` (`AppColors`, `AppType`); reuse existing widgets before adding new ones.
- Do not commit preview or screenshot PNGs in the repo root (ignored via `/*.png`).
