# Changelog

## 0.0.3

- The `air` skill asks the user before sending each bug report.
- `air-spend` and `air-intent` trigger only when the user names AIR, Spend or the Intent Network, has
  already chosen AIR for the purchase, or asks about something already there.
- Install commands and repository links point to `air3network/air-mcp-plugin`.
- Docs corrected: with `trust: untrusted`, Hermes asks before every call, read-only tools included,
  unless the user has turned approvals off.

## 0.0.2

The plugin is now **AIR Agent** (`air-agent`), a wrapper of the hosted AIR Agent MCP server at
`https://agents.mcp.air3.com`, and replaces AIR Agent KYA. The repository is now a monorepo with one
package per agent runtime.

- `packages/hermes`: a portable Agent Plugins v1 package (`plugin.json` + `mcp.json` + skills, no
  Python), installed with `hermes plugins install air3network/air-mcp-plugin#packages/hermes`.
  Hermes's own MCP client connects to the server, and its OAuth 2.1 sign-in
  (`hermes mcp login air`) connects the user's AIR account through the AIR Agent Console. The `air`
  server is declared `trust: untrusted`, so Hermes asks before every call unless the user has
  turned approvals off, and gets a 300 s tool-call timeout for the tools that wait on the user or a
  delivery.
- `packages/openclaw`: a Codex-format OpenClaw bundle (`.codex-plugin/plugin.json` + `.mcp.json` +
  skills), published to ClawHub as `@air3/air-agent`. The user adds the `air` server with
  `openclaw mcp add … --auth oauth` and signs in with `openclaw mcp login air`.
- 46 tools served by the server: the AIR account and proofs (`get_public_key`, `air_credentials`,
  `air_verify_by_agent`, `air_send_feedback`, `intent_access`), Spend (product search, checkout and
  payment, orders, refunds, cards, spending limits, purchase instructions: 27 `spend_` tools) and,
  for Intent Network closed-beta users, the 14 `intent_` tools. Listed in each package's `TOOLS.md`.
- The server's skills `air`, `air-spend` and `air-intent` ship in both packages, each with a note on
  tool names (`mcp__air__<tool>` in Hermes, `air__<tool>` in OpenClaw) and sign-in for both runtimes.
  The two packages' `skills/`, `TOOLS.md` and `LICENSE` are identical copies.
- Removed: `kya_visit`, `air_whoami`, the `hermes air` CLI, `/air`, the `pre_tool_call` approval
  hook, the local P-256 agent key and the Python dependencies. Proofs now go through
  `air_verify_by_agent`. Defaults move from the AIR sandbox to production.

## 0.1.2

- `kya_visit` only reaches sites on public addresses. Each site connection resolves the host, refuses
  it unless every address is public (no private, loopback, link-local, CGNAT or cloud-metadata
  addresses, IP literals included), and connects to the address it checked, so DNS rebinding can't
  get around it. Site requests ignore proxy environment variables and don't follow redirects.
- Localhost sites (http or https) work only in mock mode or with the new `allow_local_sites` setting
  (default off). Plain http to localhost outside mock mode is no longer allowed by default.
- `httpcore` is now a declared dependency (it was already pulled in by `httpx`).

## 0.1.0

First release as **AIR Agent KYA**.

- Renamed to **AIR Agent KYA**: plugin `air-agent-kya` (was `air-kya`), skill `air-agent-kya`,
  toolset `air_agent_kya`. Commands (`hermes air …`, `/air`) and tools (`kya_visit`, `air_whoami`)
  are unchanged.
- An existing delegation under the old `air-kya` plugin-data dir is copied over on first use, so no
  new `hermes air login` is needed.
- Endpoint and storage overrides moved from environment variables (`AIR_PARTNER_ID`,
  `AIR_CONSOLE_URL`, `AIR_API_URL`, `AIR_CREDENTIAL_API_URL`, `AIR_KYA_AGENT_DIR`) to plugin settings
  (`partner_id`, `console_url`, `api_url`, `credential_api_url`, `agent_dir`). Defaults unchanged.
- `requires_hermes: ">=0.23.0"`, author, LICENSE, CI, disclosures and catalog entry draft added.

## Pre-release history (as `air-kya`)

### air-kya 0.2.1

- An agent that isn't delegated now gets the site's no-proof (Standard) catalog with a hint, instead
  of a `NOT_DELEGATED` error.
- `hermes air visit` prints the catalog name (Standard / VIP).

### air-kya 0.2.0

- Rewritten to match mocaverse/air-kya `agent/`: AIR Console device-code login, SPKI PEM session
  proof, `/.well-known/air-kya`, `POST /kya/challenge`, `X-AIR-KYA`, mock profiles.

### air-kya 0.1.0

- First draft (superseded).
