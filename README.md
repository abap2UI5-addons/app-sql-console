# sql-console

**[Open the browser demo](https://abap2ui5-addons.github.io/app-sql-console/)** · No SAP login required.

Choose **Run** to query the local T100 table. Then try `SELECT * FROM T100 WHERE ARBGB = 'ZDEMO'` to see the three sample messages. The browser uses SQLite and supports a subset of ABAP SQL. It has no connection to your SAP database.

Use sample data only. Reload the page to reset the demo. [How the demo works](web/README.md)

[![abap2UI5-addons](https://img.shields.io/badge/abap2UI5--addons-app-1873b4)](https://github.com/abap2UI5-addons)
[![ABAP](https://img.shields.io/badge/ABAP-Cloud%20%7C%20Standard%20%E2%89%A5%207.50%20%7C%207.02-blue)](#installation)
[![abap2UI5](https://img.shields.io/badge/requires-abap2UI5-blue)](https://github.com/abap2UI5/abap2UI5)
[![ui-toolkit](https://img.shields.io/badge/requires-ui--toolkit-blue)](https://github.com/abap2UI5-addons/ui-toolkit)
[![License](https://img.shields.io/github/license/abap2UI5-addons/app-sql-console)](LICENSE)
<br>
[![CI](https://img.shields.io/github/actions/workflow/status/abap2UI5-addons/app-sql-console/ci.yaml?branch=main&label=CI)](https://github.com/abap2UI5-addons/app-sql-console/actions/workflows/ci.yaml)
[![ABAP 7.02](https://img.shields.io/github/actions/workflow/status/abap2UI5-addons/app-sql-console/ci-702.yaml?branch=main&label=ABAP%207.02)](https://github.com/abap2UI5-addons/app-sql-console/actions/workflows/ci-702.yaml)
[![check-abap2UI5](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2Fabap2UI5-addons%2Fapp-sql-console%2Fbadges%2Fcheck-abap2ui5.json)](https://github.com/abap2UI5-addons/app-sql-console/actions/workflows/ci.yaml)
[![abap2UI5](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2Fabap2UI5-addons%2Fapp-sql-console%2Fbadges%2Fabap2ui5.json)](https://github.com/abap2UI5-addons/app-sql-console/actions/workflows/ci.yaml)

**An SQL console in your browser - no Eclipse or SAP GUI installation
needed.** Type a query, run it and look at the result as a table, with search,
filter, export and a per-user query history. Built with abap2UI5, for ABAP
developers who want a quick look at the data of a system, on ABAP Cloud as
well as on Standard ABAP.

> Part of [abap2UI5-addons](https://github.com/abap2UI5-addons) - addons and apps for [abap2UI5](https://github.com/abap2UI5/abap2UI5), installed with [abapGit](https://abapgit.org).

<img width="700" alt="image" src="https://github.com/abap2UI5-addons/app-sql-console/assets/102328295/0be2bb38-d68a-475c-910a-b341757e5862">

## Why

A quick query should not need a development environment. The SQL console of
ADT needs Eclipse, the classic tools need SAP GUI - and on ABAP Cloud there
is no SAP GUI at all. sql-console runs the query in any browser that can reach
the system, as an abap2UI5 app.

Good for:

- **ABAP developers** who want to check data without starting Eclipse or SAP GUI.
- **ABAP Cloud systems** - the Open SQL console (`src/01`) uses released
  APIs only and passes the ABAP Cloud check of CI.
- **Native SQL on Standard ABAP** - the native console (`src/02`) runs the
  statement through ADBC.

It is a developer tool, not an end-user app - read [Security](#security)
before you use it beyond a development system.

## Installation

**Requirements**

- ABAP Cloud (S/4 Public Cloud, BTP ABAP Environment, S/4 Private Cloud or
  On-Premise with ABAP for Cloud) or Standard ABAP on SAP NetWeaver AS ABAP
  7.50 or higher. The native SQL console (`src/02`, ADBC) needs Standard
  ABAP 7.54 or higher (its history table `Z2UI5_T_32` has a `UTCLONG`
  field); on ABAP Cloud, use the Open SQL console (`src/01`).
- NetWeaver 7.02 - 7.40: the branch `702`, downported automatically from
  `main` on every push, with the Open SQL console only (no `src/02`) - pull abap2UI5 and ui-toolkit from their `702` branches as well
- [abap2UI5](https://github.com/abap2UI5/abap2UI5)
- [abap2UI5-addons/ui-toolkit](https://github.com/abap2UI5-addons/ui-toolkit) - the
  popups and the utilities (context, .xlsx export, the history store). Pull
  its `main` on ABAP Cloud and 7.50 on, its `702` below

**Switched to ui-toolkit (2026-11).** The console needs layout-management and
popups no more, and keeps no utility copies of its own: popups and utilities
come from ui-toolkit. The Open SQL console's history moves with it from
`Z2UI5_T_33` to ui-toolkit's key/value store `Z2UI5_UTK4`, and starts empty - the
entries in `Z2UI5_T_33` name the console's former S-RTTI classes, which the
history no longer reads. After the pull abapGit lists `z2ui5_cl_sql_context`,
`z2ui5_cl_sql_db`, `z2ui5_cl_sql_xlsx`, `z2ui5_cx_sql_error`, the
`z2ui5_cl_sql_srt_*` classes and `Z2UI5_T_33` as deleted in the repository:
delete them. The native console keeps its history in `Z2UI5_T_32`.

**Renamed (2026-11).** The classes follow the abap2UI5 naming now: `z2ui5_sql_cl_*` is `z2ui5_cl_sql_*`, `z2ui5_sql_cx_error` is `z2ui5_cx_sql_error`, `zcl_2ui5_native_sql_console(_st)` is `z2ui5_cl_sql_native_console(_st)` and `zcl_`/`zif_association_processor` is `z2ui5_cl_`/`z2ui5_if_sql_assoc_processor`. After the pull abapGit lists the old classes as deleted in the repository: delete them, and update `?app_start=` links.

**Renumbered tables (2026-11).** The tables follow the numbering all addons share now: `Z2UI5_NSQL_C_HST` is `Z2UI5_T_32`, `Z2UI5_SQL_DB` is `Z2UI5_T_33`. The pull creates the new tables empty, and the data stays in the old ones. Copy it once per client before you delete an old table - for each pair, in a scratch report:

```abap
DATA lr_rows TYPE REF TO data.
FIELD-SYMBOLS <rows> TYPE STANDARD TABLE.
CREATE DATA lr_rows TYPE STANDARD TABLE OF ('Z2UI5_T_32').
ASSIGN lr_rows->* TO <rows>.
SELECT * FROM ('Z2UI5_NSQL_C_HST') INTO TABLE <rows>.
MODIFY ('Z2UI5_T_32') FROM TABLE <rows>.
COMMIT WORK.
```

**Steps** - with [abapGit](https://abapgit.org), in this order:

1. [abap2UI5](https://github.com/abap2UI5/abap2UI5)
2. [abap2UI5-addons/ui-toolkit](https://github.com/abap2UI5-addons/ui-toolkit)
3. this repository - branch `main`, or `702` on NetWeaver 7.02 - 7.40

**Start** - like any abap2UI5 app:

| App | Class | Start |
|---|---|---|
| ABAP SQL Console (Open SQL) | `z2ui5_cl_sql_app_01` | `?app_start=z2ui5_cl_sql_app_01` |
| Native SQL Console (ADBC, Standard ABAP only) | `z2ui5_cl_sql_native_console` | `?app_start=z2ui5_cl_sql_native_console` |

## Usage

**ABAP SQL Console** (`z2ui5_cl_sql_app_01`, package `src/01`)

1. Type an ABAP SQL query into the editor - it starts with `Select * from T100`.
2. Set **Max Rows** (default 500) and press **Run**.
3. The result comes up as a table: search it, filter it with a range popup and
   export it with the spreadsheet button.
4. Every run goes into your history as an entry of its own; a search or a
   filter on the result updates the entry of that run. The newest 100
   entries are kept. Select an entry to load the query and its result again,
   or clear the history.

**Native SQL Console** (`z2ui5_cl_sql_native_console`, package `src/02`)

The same idea for native SQL: the statement runs through ADBC, with a
**Fallback Limit** (default 100) added when the statement has no limit of its
own, a data preview and a query history (table
`Z2UI5_T_32`) whose entries you load again or delete. Association path
expressions in the statement are mapped to joins (`z2ui5_cl_sql_assoc_processor`).

## Features

* Execute SQL commands
* Data preview with search, range filter and .xlsx export (written in the backend, no browser add-on)
* Save query history

## Security

This is a developer tool. It runs the SQL the user enters, without an authorization check of its own; the native path additionally uses ADBC and therefore bypasses ABAP authorizations and client separation. Before using it beyond a development system, add your own authorization checks and restrict who may run the app.

**That is a deliberate decision, not an open item.** abap2UI5 itself has no
central authorization hook either: the framework leaves the check to the app,
and this addon leaves it to the installation. Which check is the right one -
`S_TABU_NAM`, `S_TABU_DIS`, an authorization object of your own, or what ABAP
Cloud releases - depends on the system the addon runs in, so none is built in
and none is planned. Whoever opens the app to more people than its developers
adds the check that fits their system.

The query history is stored as documents in `Z2UI5_UTK4` (Open SQL console, ui-toolkit's key/value store)
and `Z2UI5_T_32` (native console) and read back into objects when an entry is
loaded. Whoever can write those tables - SE16N, this console's own native SQL,
a table upload tool - chooses what is read back. The console therefore loads
only rows of the current user whose content names that user and id too, and
refuses a stored document that names any class but the S-RTTI type
descriptions it wrote. Keep both tables out of reach of generic table editors
on any system where more than the developers use the console.

## Limitations

* Extend the input-to-SQL translation
* Run the Open SQL console on a real ABAP Cloud system - it passes the ABAP
  Cloud check of CI, but has not been tried on one (the native console stays
  Standard ABAP only)

## Development

```sh
npm ci
npm run check       # abaplint Standard + ABAP Cloud, abap2UI5-linter, rename check
npm run check:702   # the 7.02 gate: a downported copy of src/ in build/702, linted
npm run unit        # ABAP Unit on abap2UI5's transpiled Node runtime
```

`npm run check`, `npm run check:702` and `npm run unit` run the same steps as CI. The manual `build-rename` workflow
pushes a namespace-renamed copy to a branch `rename_<name>` for a parallel
installation.

## Contributing

Issues and pull requests are welcome - whether you're fixing bugs, adding new
functionality, or improving documentation. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT - see [LICENSE](LICENSE).

Credits: logic for query to ABAP SQL translation used from
[ZTOAD](https://github.com/marianfoo/ztoad), integrated by
[choper725](https://github.com/choper725).
