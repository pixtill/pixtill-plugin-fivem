# Pixtill Plugin (FiveM)

Connects a FiveM server to a [Pixtill](https://pixtill.com) store: polls the API for paid-order
commands and runs them on the server.

- **Runtime:** FXServer (server-side resource, Lua 5.4)
- **Design:** hexagonal (Ports & Adapters), SOLID, DRY — the domain and application layers carry no
  FiveM dependency and are fully unit-tested.
- **No database:** player presence is checked live via the player natives.

## Quick start

1. Copy this folder into your server's `resources/` as `pixtill-plugin-fivem`.
2. Set your credentials and `ensure` the resource in `server.cfg` — see
   [server.cfg.example](server.cfg.example).
3. Restart the server. `pixtill reload` re-reads config without a restart.

```cfg
set pixtill_apiKey "your-api-key"
set pixtill_serverUuid "your-server-uuid"
ensure pixtill-plugin-fivem
```

## Development

No host install needed — the Lua toolchain runs in Docker:

```bash
docker compose build
docker compose run --rm test   # runs the test suite
```

See [Development](docs/development.md) and [Testing](docs/testing.md) for subsets, coverage, and a
local toolchain alternative. Contributions: [CONTRIBUTING.md](CONTRIBUTING.md).

## Documentation

- [Installation](docs/installation.md) — requirements, install, first run
- [Configuration](docs/configuration.md) — settings reference (convars + `config.lua`)
- [Development](docs/development.md) — architecture, add an adapter, the async boundary
- [Testing](docs/testing.md) — run tests, coverage
