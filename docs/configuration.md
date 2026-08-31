# Configuration

Settings come from two places, in order of precedence:

1. **`server.cfg` convars** (`set pixtill_<name> "..."`) — always win when set.
2. **`config.lua`** (`Config.<name>`) — non-secret defaults.

Secrets (`apiKey`, `serverUuid`) are read **only** from convars, so they stay out of the resource files and out of git.

| Setting       | Convar                 | config.lua            | Required | Notes                                                                                                                                                       |
|---------------|------------------------|-----------------------|----------|-------------------------------------------------------------------------------------------------------------------------------------------------------------|
| API key       | `pixtill_apiKey`       | —                     | **yes**  | Authenticates the plugin (`X-API-Key`). Treat like a password; masked in logs. Empty ⇒ polling does not start.                                              |
| Server UUID   | `pixtill_serverUuid`   | —                     | **yes**  | Which server's commands to fetch. Must be a valid UUID.                                                                                                     |
| API base URL  | `pixtill_apiUrl`       | `Config.apiUrl`       | no       | Default `https://api.pixtill.com/v1`. **Use HTTPS in production** — over plain HTTP the key and commands travel in the clear (the plugin warns at startup). |
| Poll interval | `pixtill_pollInterval` | `Config.pollInterval` | no       | `30s`, `1m`, `2m30s`, `500ms`, or a bare number of seconds. Minimum 5s (lower values are raised, not rejected).                                             |
| Debug logs    | `pixtill_debug`        | `Config.debug`        | no       | `true`/`1`/`yes` to log request/response bodies. **Sensitive** — diagnosis only.                                                                            |

## Examples

Minimal `server.cfg`:

```cfg
set pixtill_apiKey "sk_live_xxx"
set pixtill_serverUuid "3f2504e0-4f89-41d3-9a0c-0305e82c3301"
ensure pixtill-plugin-fivem
```

Slower poll interval:

```cfg
set pixtill_apiKey "sk_live_xxx"
set pixtill_serverUuid "3f2504e0-4f89-41d3-9a0c-0305e82c3301"
set pixtill_pollInterval "1m"
ensure pixtill-plugin-fivem
```

Leave `pixtill_apiUrl` unset to use the default `https://api.pixtill.com/v1`; override it only if you self-host Pixtill,
pointing it at your own instance's API base URL.

Changing any value takes effect on the next `pixtill reload` or server restart.

## Security

The API key grants full store access. Keep it in `server.cfg` (not in the resource), never commit it, keep `debug` off
in production, and rotate the key if it leaks.
