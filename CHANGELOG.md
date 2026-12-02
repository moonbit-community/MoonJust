# Changelog

This file records user-visible changes recovered from the repository's commit
and pull-request history. MoonJust follows Semantic Versioning independently of
the upstream just version it implements.

The repository has not created Git tags or GitHub Releases yet. Dates below are
the dates on which the corresponding moon.mod version entered source history;
early 0.3.0 through 0.7.0-alpha.1 entries were development snapshots, not
published releases.

## cli/just 0.1.0 - 2026-12-02

The first release under `cli/just` carries forward `ZSeanYves/MoonJust` 0.1.4
and its just 1.59.0 compatibility. The previous module is deprecated. Run
`moonx cli/just` to use the new module. Its `--version` output is `moonjust v0.1.0`.

## 0.1.4 - 2026-11-29

### Fixed

- Restored compatibility with MoonBit 1.0.0-rc1. File and stdin reads now pass
  bounded mutable views to the async reader.

## 0.1.3 - 2026-11-19

### Changed

- The CLI now targets just 1.59.0. A standalone `-d` starts justfile discovery
  in the requested directory. Discovery accepts multiple `--justfile-name`
  candidates, and `--usage` accepts a module. Recipes can set their own
  timestamp format and select cache-key environment variables.
- Import duplicate diagnostics and override order follow upstream. Recipe
  listing evaluates the metadata it displays and skips unrelated assignments.
- Compatibility reports now use schema 5. Live CLI comparisons, upstream
  document checks, indexed MoonBit assertions, scoped smoke tests and
  repository-only checks have distinct counts. The strict runner exercises
  the pinned README examples, example files and changelog with both CLIs.
  [Coverage definitions](tests/compatibility/README.md#reading-a-coverage-report)

## Earlier maintenance

### Changed

- Rebuilt MoonJust as a binary-only module with the executable in the root
  package. moon run . replaces the former cmd/just path.
- Removed the public api facade and moved all implementation packages under
  internal/; this intentionally breaks the former MoonBit library surface but
  does not change the just-compatible executable contract.
- Established explicit application, project, query, planner, runtime, and Host
  ownership around one forward-only execution chain.
- Grouped Host contracts and the fs, native, process, testkit, and wasm
  adapters below internal/host/.
- Replaced the old executor/scheduler split with planning-owned graph and
  schedule models plus runtime-owned process coordination.
- Replaced custom release, architecture-count, contract-count, Python, Rust,
  shell, C, and spike tooling with focused MoonBit behavior, compatibility,
  platform, and benchmark runners.
- Made `moon.mod` version 0.1.2 authoritative for the executable identity and
  added a preflight check that rejects a mismatched `--version` response.
- Expanded compatibility evidence to schema 3: one auditable row for each of
  the 2,417 pinned upstream identities, with real fixture, local test, exact
  upstream source anchor, execution state, target platform, and candidate
  digest. The inventory is 1,446 differential, 916 MoonBit spec, 34 completion
  exclusions, and 21 signal exclusions. Functional known differences are zero;
  `--version` and `--help` are reported separately as product identity.
- Vendored the official just 1.57.0 source and test trees as immutable anchor
  material. Strict validation rejects missing files, stale line anchors,
  duplicate mappings, source-only evidence, and any `stdout.regex` or
  `stderr.regex` file.
- Added a pure MoonBit three-platform coverage merger. Native and Wasm reports
  from Linux, macOS, and Windows are checked by upstream identity rather than
  by aggregate test counts.
- Reworked the benchmark runner around larger workloads, warmups, interleaved
  batches, ratio intervals and JSON gate artifacts for Native and Wasm. Wasm
  runner arguments now use the required `moonrun ... -- ...` form.

### Performance

- Reused invocation Host snapshots and fused redundant Wasm source reads.
- Kept project loading and single-root semantic compilation on cached,
  allocation-conscious paths.
- Added safe synchronous paths for static CLI, summary, format, check, recipe
  parsing, unchanged formatting, and empty dry-run requests.
- Avoided dry-run execution-host/task materialization and retained optimized
  empty DAG planning.
- Reduced Windows drive-path conversion and repeated process-resolution work.
- Added runtime-floor and paired benchmark evidence while preserving the
  regular Moon build/publish path.

### Fixed

- Preserved loader candidate error precedence, project dependency diagnostics,
  source-size limits, and async signal compatibility while optimizing.
- Made candidate executable paths stable after compatibility runners enter an
  isolated case directory.
- Made platform differential output exact and independent of per-process
  temporary working-directory names.
- Pinned every accepted diagnostic difference to exact candidate bytes with a
  pure MoonBit SHA-256 implementation.

### Verification

- The maintained executable corpus contains 1,417 scenarios. The current
  Native Unix run has 1,445 applicable exact identities and one explicit
  Windows defer; the aggregate gate requires all 1,446 differential identities
  to execute on their declared platform. Functional known differences are 0.
- The strict upstream report covers all 2,417 identities with 916/916 MoonBit
  specs actually executed and verified against `moon test --outline`.
- Wasm compatibility uses the same fixtures through `moonrun`; OS, architecture,
  and CPU facts are passed to the portable host. Recursive `just_executable()`
  fixtures are exercised through the pure-MoonBit native re-entry launcher,
  while direct `moonrun` use remains limited by the host's child-process model.
- Native/Wasm rewrite comparisons against the performance baseline have median
  1.00x; artifact growth remains below one percent on both targets.
- PR #69 passed the logic-rewrite validation, and PR #70's latest CI run
  (33468089255) passed Ubuntu, macOS, Windows, Wasm, formatting/interface, and
  official differential jobs.
- The current benchmark artifacts are observational: pull requests collect one
  batch of 15 samples, Unix runtimes are often below 20 ms, and CI does not
  invoke the optional performance `--enforce` flag. They should not be read as
  proof that every performance threshold is met.

## 0.1.1 - 2026-08-25

### Changed

- Prepared the ZSeanYves/MoonJust Mooncakes package at version 0.1.1 and
  refreshed the English release documentation.
- Adopted the latest compatible MoonBit dependency set and made registry update
  handling more resilient.
- Removed MoonJust-owned signal forwarding in favor of direct-child lifecycle
  behavior and explicit async-only compatibility evidence.
- Consolidated CI orchestration and separated platform, official differential,
  and release-evidence checks.

### Fixed

- Waited for direct child completion while draining stdout/stderr concurrently.
- Preserved the documented signal-forwarding limitation rather than masking it
  with private process-group behavior.

## 0.1.0 - 2026-08-24

### Added

- Completed the just 1.57 command surface across parsing, formatting, semantic
  validation, project loading, evaluation, queries, recipe execution,
  concurrency, caching, environment composition, working directories, terminal
  interaction, and Native/Wasm Host adapters.
- Added Linux, macOS, Windows, and Wasm compatibility evidence plus package,
  artifact, dependency, provenance, repeatability, and upgrade checks.

### Changed

- Renamed the module from moonbit-community/MoonJust to ZSeanYves/MoonJust and
  reset development metadata from 0.7.0-alpha.1 to the first intended package
  version, 0.1.0.
- Returned implementation packages to src/ for the Phase 12 layout, removed
  project-owned production C shims, and retained platform behavior in MoonBit.
- Classified the full historical 2,417-row upstream inventory and documented
  completion, host, and signal boundaries explicitly.

## Development Metadata History

These versions appeared in moon.mod while the implementation was being built.
They were never represented by repository tags or GitHub Releases.

### 0.7.0-alpha.1 - 2026-08-13

- Added source-package, cross-platform artifact, checksum, SBOM, provenance,
  tamper-resistance, and upgrade/rollback engineering.
- Marked the release-engineering snapshot as pre-release metadata.

### 0.7.0 - 2026-08-13

- Added platform and terminal facts, interactive flows, Markdown extraction,
  and broad Tier B compatibility convergence work.
- Completed the then-current upstream registration classification and platform
  matrix.

### 0.6.0 - 2026-08-11

- Added bounded scheduling, parallel and subsequent dependencies, deterministic
  failure selection, persistent cache keys, leases, atomic publication,
  corruption recovery, and cross-process contention handling.

### 0.5.0 - 2026-08-10

- Added the sequential recipe executor, process adapters, ordinary and script
  recipes, dry-run behavior, output capture, effectful evaluation, and
  cancellation cleanup.

### 0.3.0 - 2026-08-07

- Added the composed Native/Wasm query CLI: check, format, init, list, show,
  summary, usage, evaluate, dump, and JSON inspection.
- Added atomic Host filesystem operations, dotenv, invocation parsing, working
  directory modeling, and environment composition during the following Phase 7
  work on this metadata line.

### 0.1.0 - 2026-08-04

- Established the repository, pinned official just 1.57.0 at commit
  e01a6bd7e7a30baf86bc86d2b95b0998ebbdc36f, and created the initial
  differential inventory.
- Added source/span, diagnostics, lexical paths, Host contracts, the lexer,
  parser, syntax tree, formatter, Markdown tangle, semantic compiler, loader,
  evaluator, builtins, and the first Native/Wasm adapters.

[Unreleased]: https://github.com/moonbit-community/MoonJust/compare/8ae279fe...HEAD
[0.1.1]: https://github.com/moonbit-community/MoonJust/commit/8ae279fef0e3f445b19c57c24f34aa921165f1cb
[0.1.0]: https://github.com/moonbit-community/MoonJust/commit/354869e00f88af167ce5fdb0a38a1f6687c71122
