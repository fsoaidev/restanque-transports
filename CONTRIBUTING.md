# Contributing

Code, comments, documents and file names are in English.

The project is at the architecture stage: there is no build yet. Remarks on the
documents are welcome as issues.

## Before proposing a change

- A new need starts with a requirement in
  [docs/requirements](docs/requirements/functional-requirements.md).
- A choice between several solutions is recorded in
  [docs/adr](docs/adr/README.md). An accepted record is not rewritten: a new one
  replaces it.
- A change of requirement also updates the
  [traceability matrix](docs/requirements/traceability-matrix.md), the
  [model](docs/architecture/README.md) and, if needed, the
  [threat model](docs/security/threat-model.md).

## Rules for the code

These rules will be checked by the build. They come from
[ADR 0012](docs/adr/0012-quality-rules.md).

- At least 90% of branches covered, and 95% in the core.
- A mutation score of 80%, and 90% in the core, before a release.
- A comment on every class and method, tests included.
- Only the dependencies of [structure.sysml](docs/architecture/structure.sysml),
  without a cycle.
- No third-party dependency in `restanque-transport-core`.
- No message content, private key or password in logs and errors.

Tests cite the identifier of the requirement that they verify.

## Model

The SysML v2 files are checked with the pilot implementation, loaded in the
order given by the [architecture page](docs/architecture/README.md).

## Commits and versions

- Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/),
  for example `feat(udp): join a multicast group`.
- Versions follow [Semantic Versioning](https://semver.org/). Tags have no `v`
  prefix.
- All modules share the same version.
