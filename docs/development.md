# Development

## Environment

No host install is needed — the toolchain runs in Docker. Build once, then run any command through
the `test` service:

```bash
docker compose build
docker compose run --rm test                    # run the tests
docker compose run --rm test busted spec/domain # or any other command
```

Full options (subsets, coverage, a local toolchain instead of Docker) are in
[testing.md](testing.md).

## Architecture (Ports & Adapters)

The plugin is split so that all business logic is independent of FiveM and therefore unit-testable.

```
src/pixtill/
  domain/          Value objects (ApiKey, ApiUrl, ServerUuid, PollInterval, PlayerIdentifier,
                   ConsoleCommand, CommandId) + entities (QueuedCommand, CommandResult,
                   PixtillConfiguration). Pure, immutable, self-validating.
  application/     ProcessCommandQueueTask (one poll cycle) and PixtillPlugin (lifecycle: load
                   config, schedule, reload, stop). Depend only on ports.
  port/            contracts.lua — the method set each port must provide, plus a fail-fast
                   `ensure()` used by the composition root.
  infrastructure/  Adapters implementing the ports:
                     http/     command_codec (pure wire<->domain), citizen_api_client (+ factory)
                     config/   config_mapper (pure), citizen_config_provider (convars + config.lua)
                     player/   identifier_match (pure), citizen_player_accessor
                     command/  citizen_command_dispatcher
                     scheduler/citizen_scheduler
                     logging/  print_logger
                     platform/ citizen_platform
  bootstrap.lua    Composition root: builds adapters, checks each against its contract, wires the
                   PixtillPlugin, binds resource lifecycle + the `pixtill` command.
src/pixtill_loader.lua  Installs `require` for `pixtill.*` modules via LoadResourceFile.
```

**Dependency rule:** `domain` depends on nothing; `application` depends on `domain` + `port`;
`infrastructure` depends on all three; `bootstrap` depends on everything and is the only file that references FiveM
globals directly. Adapters keep FiveM natives injectable (with the real native as the default) so their logic can be
tested without the runtime.

## Add or change an adapter

1. Implement the port's methods (see `src/pixtill/port/contracts.lua`).
2. Take any FiveM native as a constructor argument defaulting to the global, so it can be faked.
3. Wire it in `bootstrap.lua` via `Contracts.ensure("<Port>", <adapter>)`.
4. Add a spec.

## The async boundary

FiveM's HTTP native (`PerformHttpRequest`) is asynchronous, but the application layer depends on a **synchronous**
`ApiClient`. `citizen_api_client.lua` bridges the two with a promise and
`Citizen.Await`, which is why the poll task runs inside the scheduler's `CreateThread` coroutine. Application code stays
linear and easy to test with a plain synchronous fake.
