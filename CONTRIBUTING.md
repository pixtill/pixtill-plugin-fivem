# Contributing

## Development setup

Run the tests without installing anything on your host (see [docs/testing.md](docs/testing.md)):

```bash
docker compose build
docker compose run --rm test
```

Or install the Lua toolchain locally — see [docs/testing.md](docs/testing.md).

## Before you push

- `busted` is green.
- New or changed logic has tests. Keep the `domain` and `application` layers free of FiveM globals;
  put runtime concerns in adapters with the native injected (see [docs/development.md](docs/development.md)).
- Coverage stays high: `docker compose run --rm test sh -c "busted --coverage && luacov"`.
- Docs are updated when behaviour or configuration changes.

## Commit messages

[Conventional Commits](https://www.conventionalcommits.org/). One logical change per commit.

```
<type>(<scope>): <imperative summary>

<why the change is needed and what it does at a high level>
```

- **Types:** `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `ci`.
- **Scopes** (optional): `domain`, `application`, `infrastructure`, `config`, `http`, `ci`, `docs`, …
- Summary in the imperative mood, ~50 characters, no trailing period.
- Explain **why** in the body — the diff already shows **how**.

Examples:

```
feat(http): defer commands until the target player is online
test(config): cover convar precedence over config.lua
ci: skip tests on tag pushes
```

## Pull requests

- Title follows the same Conventional Commits format.
- Fill in the PR template: what changed, why, and how it was verified.
- CI (pull request → tests) must pass before review.
