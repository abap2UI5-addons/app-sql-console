# AGENTS.md — AI Assistant Guide for abap2UI5 sql-console

> This file follows the cross-tool AGENTS.md convention and is the single
> agent instruction file of this repository — `CLAUDE.md` only points here.

## Project Overview

An SQL console in the browser, built with
[abap2UI5](https://github.com/abap2UI5/abap2UI5) — no Eclipse or SAP GUI needed.

**Language:** English — all code, comments, commit messages, PRs, issues and
documentation must be in English.

## Package Structure

| Package | Content |
|---|---|
| `src/abap/` | The app (`z2ui5_cl_sql_*`), Open-SQL query path — Standard ABAP and ABAP Cloud |
| `src/native/` | Native-SQL/ADBC path (`z2ui5_cl_sql_native_*`, `z2ui5_cl_sql_assoc_processor`), derived from [ZTOAD](https://github.com/marianfoo/ztoad) — Standard ABAP only |

## Utilities and popups: from ui-toolkit

This repository vendors no utilities of its own. It builds on
[ui-toolkit](https://github.com/abap2UI5-addons/ui-toolkit), which carries the
abap-util classes for the addons on it:

| Used here | For |
|---|---|
| `z2ui5_cl_utk_util_context` | RTTI, conversion, filters, the S-RTTI serialization of the history (`xml_srtti_*`) |
| `z2ui5_cl_utk_util_db` / `z2ui5_utk4` | the key/value store of the Open SQL console's history and draft |
| `z2ui5_cl_utk_util_xlsx` | the .xlsx writer behind the export (`z2ui5_cl_sql_export`) |
| `z2ui5_cx_utk_util_error` | the utility exception |
| `z2ui5_cl_utk_pop_confirm`, `_error`, `_filter` | the confirm, error and filter popups |

* **Nothing from the core's frozen `src/99/01`.** `z2ui5_cl_util*`,
  `z2ui5_cx_util_error` and `z2ui5_t_91` are kept in abap2UI5 for
  compatibility only.
* **A utility this repository needs and ui-toolkit has not** is added to ui-toolkit's
  copy (from the abap-util master, with its helpers), not here - ui-toolkit's
  AGENTS.md, "Utility Access".

## Dependencies

Installed alongside via abapGit; declared in the abaplint configs:

* [abap2UI5](https://github.com/abap2UI5/abap2UI5) — **pinned to a release
  tag** (the `"branch"` key of the core dependency, abap2UI5 CONVENTIONS §9):
  `scripts/core-pin.mjs` reads and moves it in every abaplint config and the
  unit runner, `bump-core` moves it to the newest release, and the weekly `ci`
  run checks the core's `main` as a canary
* [ui-toolkit](https://github.com/abap2UI5-addons/ui-toolkit) — the popups and the
  utilities

## Security

This is a developer tool. It runs the SQL the user enters, without an
authorization check of its own; the native path uses ADBC and therefore
bypasses ABAP authorizations and client separation. Before using it beyond a
development system, add your own authorization checks and restrict who may run
the app. The Open SQL console passes the ABAP Cloud check; a run on a real
ABAP Cloud system is still open (README Todo).

**Shipping without an authorization check is a deliberate decision of the
maintainer (2026-11-17), stated in the README - do not add one and do not
report its absence as a finding.**

The history documents (`z2ui5_utk4` via `z2ui5_cl_sql_history_api`,
`z2ui5_t_32` in the native console) are deserialized into objects, so they
are treated as untrusted input: `z2ui5_cl_sql_history_api` hands out only rows
of the current user whose content names the same user and id, and
`z2ui5_cl_utk_util_context=>xml_srtti_parse` refuses (raises
`z2ui5_cx_utk_util_error`) any document that names a class outside ui-toolkit's
S-RTTI copy (`xml_srtti_check_classes` - the prefix is derived from
`z2ui5_cl_utk_srt_type` by type). Every caller of the parse catches that
exception; a new reader of stored documents must go through the same parse.

## Coding Style

Follows the abap2UI5 core conventions (see its
[AGENTS.md](https://github.com/abap2UI5/abap2UI5/blob/main/AGENTS.md)): Clean
ABAP with backtick string literals and string templates (`|…{ }…|`). The
`src/native/` classes are ZTOAD-derived and keep their own style
(`errorNamespace` in `abaplint.jsonc` is loosened for them, with
`check_syntax` excludes for their test doubles; the namespace rename leaves
`src/native/` out - package.json `config.renameSkip`).

## Validation

Run `npm run check` before considering changes complete: it runs the same steps
as CI, and all of them must pass. CI comes from the shared CI template of
abap2UI5-addons (reusable workflows in
[rap-ext](https://github.com/abap2UI5-addons/rap-ext/blob/main/.github/ci/README.md),
pinned by commit in the `uses:` lines and moved by `bump-deps`); `ci` runs
one job per check:

* abaplint against Standard ABAP (`abaplint.jsonc`)
* abaplint against ABAP Cloud (`.github/abaplint/abap_cloud.jsonc`).
  `src/native/` is excluded there because it is Standard ABAP only by design:
  ABAP Cloud forbids EXEC SQL and does not release ADBC or the DDIC/ADT
  internals the package reads. `src/abap/` must stay ABAP-Cloud-clean.
* `abap2ui5lint` — the abap2UI5-linter over the app classes and their views
  (`abap2ui5lint.jsonc`)
* `npm run check:702` — the 7.02 gate of a pull request:
  `.github/scripts/check-702.sh` downports a scratch copy of `src/` in
  `build/702` and lints it with `.github/abaplint/abap_702.jsonc`, which
  leaves `src/native/` out as the `702` branch does (`src/` itself is never
  rewritten)
* `unit` — the ABAP Unit tests on abap2UI5's transpiled Node runtime, the way abap2UI5 tests itself: `npm run unit` (`.github/scripts/unit.mjs`) copies the packages into a checkout of the pinned abap2UI5 release (ui-toolkit beside it; `src/native` stays out - its ADT classes are on-premise only), downports, transpiles and runs the tests of this repository's classes
* `rename` — namespace-rename check (`.github/abaplint/rename.json`,
  against the 9-character placeholder `zabap2ui5`). It resolves types like
  `abaplint.jsonc` and lints `src/native/` too, but leaves that package out of
  the renamed output: `z2ui5_cl_sql_native_console_st` is already at the
  30-character class limit, so it cannot take a longer namespace

The other workflows:

* `build-rename` — manual workflow that pushes a namespace-renamed branch
  `rename_<name>` for a parallel install; the branch carries `src/abap/` only.
  This repository's own: the template's runs `rename.mjs`, which this
  repository does not have
* `ci-702` — writes the downported `702` branch on every push to `main`
  (`npm run auto_downport`: `npm run check:702`, then the downported copy) and
  lints it. The branch carries `src/abap/` only: the native code uses APIs
  unavailable at 7.02. Never commit to `702` by hand.

ui-toolkit is resolved at the commit `.github/deps.json` pins, in CI and in
`npm run unit`; `bump-deps` moves the pin monthly, and the weekly `ci` run
checks its `main` tip. A local `npm run check` clones its `main`. ui-toolkit's
`main` is v750 code, read by `abaplint.jsonc` and the ABAP Cloud config. The
7.02 gate (`.github/scripts/check-702.sh`) clones the pinned commit into
`build/702/.github/abaplint/ui-toolkit`, downports it with ui-toolkit's own
`abap_702.jsonc`, and `abap_702.jsonc` reads it as a local dependency (no
`url`); the published branch `702` has no such copy, so `npm run
auto_downport` points its `abaplint.jsonc` at ui-toolkit's branch `702`
(`.github/scripts/config-702.mjs`).

All `.abap`/`.xml`/config files are LF-only (`.gitattributes` enforces it).
