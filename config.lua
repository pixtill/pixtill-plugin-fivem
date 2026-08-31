-- Pixtill FiveM plugin — non-secret defaults.
--
-- Secrets (apiKey, serverUuid) do NOT belong here. Set them as convars in
-- server.cfg so they stay out of the resource files and out of version control.
-- See server.cfg.example. A convar of the same name overrides any value below.

Config = {}

-- Store API base URL. Leave the default unless you self-host Pixtill.
Config.apiUrl = "https://api.pixtill.com/v1"

-- How often to poll for new commands: "30s", "1m", "2m30s"... Minimum 5s.
Config.pollInterval = "30s"

-- Verbose HTTP logging. WARNING: reveals request/response bodies. Diagnosis only.
Config.debug = false
