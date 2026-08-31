# Testing

Unit tests use [busted](https://lunarmodules.github.io/busted/) with
[LuaCov](https://lunarmodules.github.io/luacov/) for coverage.

## Docker (no host install)

Build the image once, then run anything through the `test` service. The repo is mounted, so edits on the host are picked
up on the next run.

```bash
docker compose build                 # once
docker compose run --rm test         # run the whole suite (default command: busted)
```

The service runs `busted` by default; append your own command to run something else:

```bash
docker compose run --rm test busted spec/domain          # one folder
docker compose run --rm test busted --filter "PollInterval"  # tests matching a pattern
docker compose run --rm test sh -c "busted --coverage && luacov && tail -n 30 luacov.report.out"
```

Everything below is the same, minus the `docker compose run --rm test` prefix.

## Local toolchain (alternative)

```bash
# Debian/Ubuntu
sudo apt-get install -y lua5.4 liblua5.4-dev luarocks
luarocks install busted
luarocks install luacov
```

## Running tests

```bash
busted                       # run the suite
busted spec/domain           # a single folder
busted --filter "PollInterval"  # tests whose name matches a pattern
busted --coverage            # run with coverage, then:
luacov                       # writes luacov.report.out
```

Prefix any of these with `docker compose run --rm test` to run them in the container instead.

Configuration lives in `.busted` (spec root, `require` paths) and `.luacov` (include/exclude). No FiveM runtime is
required — the specs exercise the domain, application and pure infrastructure logic through fakes for every port
(`spec/support/fakes.lua`).

## Layout

```
spec/
  domain/           value objects, QueuedCommand, CommandResult
  application/      ProcessCommandQueueTask, PixtillPlugin lifecycle
  infrastructure/   command_codec, config_mapper, identifier_match, print_logger,
                    citizen_* adapters (natives injected as fakes)
  support/fakes.lua test doubles for every port
```

## What is and isn't tested

Everything with logic is tested. The thin transport shells that only forward to a FiveM native and cannot be exercised
off the runtime — `citizen_api_client`'s `PerformHttpRequest`/`Citizen.Await`
plumbing — are deliberately kept as small as possible; their translation logic lives in the pure, tested
`command_codec`.
