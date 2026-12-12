# Changelog

Notable changes to tsumikai, newest first. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versions follow
[Semantic Versioning](https://semver.org/spec/v2.0.0.html); while the version is below 1.0, a minor
release may change a decision or an output format, and the entry will say so.

## [0.1.1] - 2026-12-12

Both fixes can turn a change that passed under 0.1.0 amber. They apply to Express applications whose
model names its control markers under `conventions`.

### Fixed

- Removing a route registration that carried only a guard and no handler, such as
  `app.put('/api/items/:id', isAuthorized())`, was treated as a route removal and passed. It is now
  reported as "Control removed from PUT /api/items/{id}" and needs review.
- Removing a path guard, such as `app.use('/api/items', isAuthorized())`, passed when no route in the
  same file depended on it. It is now reported as "Control removed from /api/items" and needs review,
  unless the guard still applies through the same or a parent path.

### Changed

- `--reviewed-by` also clears a "Control removed" item. It still never clears missing test evidence, a
  failed test or a prohibited configuration.

## [0.1.0] - 2026-12-12

First release on PyPI.

### Added

- `tsumikai check`: threat-models a change, or the whole repository with `--full`, applies STRIDE and
  returns green, amber or red with exit codes 0, 2 and 1 (3 for a run error).
- `impact`, `explain`, `coverage`, `doctor`, `validate`, `controls`, `story`, `baseline`, `init` and the
  optional `hypothesize` commands.
- Route extraction for FastAPI and Flask (followed into the functions a handler calls), Express, NestJS,
  Next.js, Spring, ASP.NET, Go routers and Laravel, plus OpenAPI documents, Terraform and GitHub Actions
  workflows. See [Supported stacks and limits](docs/supported-stacks.md).
- Evidence from JUnit results bound to a control and a route, SARIF findings, Terraform plans, owner
  assumptions, dated exceptions and baseline debt.
- Coverage gaps: a changed file that cannot be analysed is amber, not a silent pass.
- A composite GitHub Action (`action.yml`) and ready-to-copy CircleCI and GitHub Actions configurations.

[0.1.1]: https://github.com/kademoslabs/tsumikai/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/kademoslabs/tsumikai/releases/tag/v0.1.0
