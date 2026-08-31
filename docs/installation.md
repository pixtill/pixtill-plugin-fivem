# Installation

## Requirements

- A FiveM/FXServer instance you control.
- A Pixtill store with an **API key** and the **server UUID** (Pixtill panel → Settings → API keys, and Pixtill panel →
  Servers).

## Steps

1. **Copy the resource.** Place this folder in your server's `resources/` directory. The folder name must be
   `pixtill-plugin-fivem` (it must match the `ensure` line and the resource name the plugin reads at runtime).

2. **Configure `server.cfg`.** Copy the block from [`server.cfg.example`](../server.cfg.example):

   ```cfg
   set pixtill_apiKey "paste-your-api-key-here"
   set pixtill_serverUuid "00000000-0000-0000-0000-000000000000"
   ensure pixtill-plugin-fivem
   ```

   Keep `pixtill_apiKey` out of version control — it grants full store access.

3. **Start it.** Restart the server, or from the live console:

   ```
   refresh
   ensure pixtill-plugin-fivem
   ```

## Verify

Watch the server console on start. A healthy boot logs:

```
[Pixtill] Configuration loaded: apiUrl=..., serverUuid=..., pollInterval=30s, debug=false
[Pixtill] Pixtill started - polling API every 30s for server ....
```

If credentials are missing you'll instead see:

```
[Pixtill] ERROR: Pixtill requires configuration - set apiKey and serverUuid ...
```

The plugin then idles (no polling) until you fix the config and run `pixtill reload` or restart.

## Reload without a restart

```
pixtill reload
```

Runnable from the server console, or in-game by a player whose ace has `command.pixtill`
(`add_ace group.admin command.pixtill allow`).
