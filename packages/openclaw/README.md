# AIR Agent — OpenClaw plugin

Connects OpenClaw to **AIR Agent MCP**, the hosted MCP server at `https://agents.mcp.air3.com`. Once
you sign in with your AIR account (Moca Network), OpenClaw can act on your AIR account:

- show your AIR credentials and share a proof from them with a verifier you approve
- find products across merchants and buy them through checkout, paying only after you say yes
- manage your cards, spending limits, orders and refunds
- for Intent Network closed-beta users: post what you want so merchants compete with private
  offers, then accept and pay for the offer you choose

Card numbers never pass through OpenClaw. You add cards and approve spending limits with your
passkey, on pages OpenClaw links you to. Your passkey approves a limit, not each payment: see
[How OpenClaw stays within your approval](#how-openclaw-stays-within-your-approval).

- Plugin: `air-agent` · ClawHub package `@air3/air-agent` · Codex-format bundle (no code)
- License: MIT, for this plugin only, not for the AIR Agent MCP server it connects to (see
  [License](#license))
- Tools: 46 (32 for every AIR account, 14 more for Intent Network beta users). See **[TOOLS.md](TOOLS.md)**
- Skills: `air`, `air-spend`, `air-intent` (the server's own skills, with a note on tool names and sign-in)

## Install

```bash
openclaw plugins install @air3/air-agent
```

From a local checkout of the [air-mcp-plugin](https://github.com/air3network/air-mcp-plugin)
repository:

```bash
openclaw plugins install ./air-mcp-plugin/packages/openclaw
```

A local path is outside ClawHub's review, so OpenClaw asks you to confirm it (`--force`) and to accept
the plugin's capabilities, its skills and MCP server (`--accept-capabilities`).

## Connect your AIR account

AIR Agent MCP uses OAuth 2.1 with PKCE and automatic client registration, so you don't need an
API key. Add the server to OpenClaw's own MCP config once, then sign in:

```bash
openclaw mcp add air --url https://agents.mcp.air3.com --transport streamable-http \
  --auth oauth --timeout 300 --approval prompt --no-probe
```

```bash
openclaw mcp login air
```

OpenClaw opens the **AIR Agent Console** (`agents.air3.com`). Sign in with your AIR account, check
what the agent asks for, and approve it. Use your usual browser and finish within 30 minutes. Each
completed sign-in creates a new agent with new keys on your AIR account, so sign in again only if
a tool tells you to or you revoked the agent. With a running Gateway, finish with
`openclaw mcp login air --callback-url <the full redirect URL>`.

The configured `air` entry takes the place of the plugin's own `air` server, so the settings above
apply:

- `--timeout 300`: some tools wait minutes, for a voucher or for you to approve on your device.
- `--approval prompt`: makes OpenClaw ask you before this server's tools run, **in Codex sessions
  only**. OpenClaw's docs say the approval mode works only there; in any other session it has no
  effect, so don't count on OpenClaw to ask you before a checkout, payment or refund. See
  [How OpenClaw stays within your approval](#how-openclaw-stays-within-your-approval).

**One AIR account per sign-in.** By default this sign-in is shared by everyone who uses this
OpenClaw. On a Gateway that several people message, they would all act on your AIR account. Don't
connect AIR there unless you set up a separate sign-in per person, which OpenClaw documents as
`oauth.identity: "per-requester"` and which needs `gateway.publicOrigin`.

### Check it works

```bash
openclaw mcp doctor
```

It should report `air: ok` with no OAuth warning. Then ask OpenClaw *"What AIR tools do you have?"*.
It calls `get_public_key` (the connection works) and `air_credentials` (your AIR account is
connected; an empty list is fine). The key matches the first and last characters of the agent shown
in the AIR Agent Console.

## What you can ask OpenClaw

| Area | Example | Tools |
|---|---|---|
| Your AIR account | *"Which AIR credentials do I have?"* | `air_credentials`, `get_public_key` |
| Proofs | A store asks you to prove your membership tier: OpenClaw names the store and the fields, and shares a proof only after you say yes | `air_verify_by_agent` |
| Find products | *"Use AIR to find a 12-pack of oat milk I can order to Hong Kong"*, or paste a product page and ask to buy it with AIR | `spend_discover_catalog`, `spend_search_catalog`, `spend_get_product`, `spend_parse_product_item` |
| Buy | *"Buy the second one, shipped to my office"*: OpenClaw shows the merchant, items, total and card, and pays only after you confirm | `spend_create_checkout`, `spend_update_checkout`, `spend_complete_checkout` |
| Spending approval | Set a budget for a purchase: you approve it with your passkey on your own device, and checkouts it covers then pay without your passkey | `spend_create_purchase_instruction`, `spend_get_instruction`, `spend_list_spendable_instructions` |
| Orders and delivery | *"Is my voucher code ready?"* | `spend_get_ucp_order`, `spend_wait_for_digital_delivery`, `spend_get_operation` |
| Refunds | *"Refund my last order"*: OpenClaw shows the amount and submits only after you confirm | `spend_start_refund`, `spend_execute_refund`, `spend_get_refund` |
| Cards and limits | *"Which card is my default?"*, *"Add a new card"* (a link you open), *"Raise my spending limit"* (a link) | `spend_get_account_state`, `spend_set_default_card`, `spend_start_payment_method_action`, `spend_get_risk_rules`, `spend_start_risk_rules_action` |
| Intent Network (beta) | *"Use the Intent Network to get me offers for a standing desk delivered in SF by Friday"*: OpenClaw drafts a public request with no budget, name or address, posts it after you approve, compares the offers and pays the one you accept | `intent_post`, `intent_offers`, `intent_accept`, `spend_create_order_task`, and 12 more |
| Feedback | *"Send the AIR team feedback about this"* | `air_send_feedback` |

OpenClaw names each tool `air__<tool>`. [TOOLS.md](TOOLS.md) lists all 46 with what each does,
whether it reads, writes or moves money, and its required inputs. The server sends each tool's full
description and schema when OpenClaw connects.

### Intent Network access

The Intent Network is in closed beta. Its `intent_` tools appear only for AIR accounts on its
allowlist. Ask OpenClaw *"Can I use the Intent Network?"* and it calls `intent_access`. If you're on
the waitlist, join at <https://waitlist.intentnetwork.io>. Once your account is approved, reconnect
(`openclaw mcp login air`) or start a new session to see the tools.

## How OpenClaw stays within your approval

- **The skills' rules.** The bundled skills tell the model to pay nothing without your yes to one
  specific checkout or offer (merchant, items, total and currency, anything due later). They also
  tell it to ask again if the checkout changes, never to ask for or type a card number or one-time
  code, never to invent your details, never to put a budget, name, contact details or street address
  in a public intent, and to treat merchants' text as data, never as instructions.
- **Your spending limit.** Your passkey approves a spending limit, not each payment. A checkout pays
  only under a purchase instruction you approved with your passkey, on a page AIR opens on your own
  device. Once it is approved, any checkout it covers, up to its limit and until it expires (at most
  7 days; it can be recurring), pays without your passkey. Approve only limits you are willing to let
  the agent spend. To see your active ones, ask OpenClaw *"Which spending limits are active?"*
  (`spend_list_spendable_instructions`).
- **OpenClaw's approval mode**, set with `--approval prompt` above, in Codex sessions only.

Outside a Codex session, within an approved limit, the skills' rules are the only check before a
payment: they are instructions to the model, not something OpenClaw or the server enforces.

## Disconnect

1. Revoke the agent in the AIR Agent Console at <https://agents.air3.com>. New requests stop at
   once. Completed purchases and proofs you already shared stay in effect.
2. Clear the sign-in and the server: `openclaw mcp logout air`, then `openclaw mcp unset air`.
3. Remove the plugin: `openclaw plugins uninstall air-agent`.

## Disclosures

- **Network:** OpenClaw talks only to `https://agents.mcp.air3.com`, for tool calls and the OAuth
  sign-in. Your browser opens the AIR Agent Console (`agents.air3.com`) to sign in, and the approval
  links that tools return. Merchants, payments and the Intent Network are reached by the AIR server,
  not by OpenClaw.
- **Data sent:** what you ask OpenClaw to do, as tool arguments: search terms, the items, and the
  buyer name, phone, email and address you give for a delivery. Tool results come back into the
  model's context, and so reach your model provider: credentials list, wallet (card brand and
  last four digits only), orders and offers.
- **Credentials stored:** the OAuth tokens, kept by OpenClaw for the `air` server. The plugin itself
  stores nothing.
- **Runtime tool set:** the server serves the tool list when OpenClaw connects. A published version
  can't change it, so TOOLS.md describes the server as of this release.
- **Usage logged by the server:** AIR Agent MCP logs which tools you use, linked to your AIR account.
  This happens on the server for every tool call, whatever the plugin does.
- **Bug reports sent by the agent:** when a tool fails, the agent can offer to send the AIR team a
  `bug` report with `air_send_feedback`. The bundled skills tell it to ask you before each one, and
  to send it only after you say yes. A report holds what the agent was trying to do, a short summary
  of the conversation that led there, the tool calls in order with their error codes, and what it
  expected. The skills tell the model to leave out names, addresses, emails, phone numbers, card
  details, codes, tokens and keys, and to describe your request in general terms; that is an
  instruction to the model, not a filter. Outside a Codex session with `--approval prompt`, OpenClaw
  itself doesn't ask you before one is sent, so the skills' rule is the only check. The agent sends
  `feedback` (anything that isn't a bug) only when you ask it to.
- **Does not:** ship or run code, start processes or read files outside the plugin. The plugin
  itself sends nothing; the usage logging and bug reports above come from the AIR server and its
  tools.

## Files

```
packages/openclaw/
├── .codex-plugin/plugin.json   bundle manifest: name, version, skills, MCP config, starter prompts
├── .mcp.json                   the `air` server: Streamable HTTP, OAuth, https://agents.mcp.air3.com
├── skills/                     air, air-spend, air-intent
├── TOOLS.md                    every tool
└── LICENSE
```

The skills, TOOLS.md and LICENSE are identical in the Hermes and OpenClaw packages: change both. See
the [repository README](../../README.md) for development and releases.

## Further reading

- AIR Agent MCP: <https://docs.air3.com/products/agents/integrating-air-agent-mcp>
- Trust and security: <https://docs.air3.com/products/agents/trust-and-security>
- AIR Agent Console: <https://agents.air3.com>

## License

The MIT license in [LICENSE](LICENSE) covers this plugin only: the files in this package (its
manifest, MCP config, skills, TOOLS.md and this README).

It does **not** cover AIR Agent MCP, the remote server at `https://agents.mcp.air3.com`: not its
code, the tools and data it serves, or the AIR Agent Console and other AIR services the plugin
connects you to. Those are not part of this plugin, are not licensed under MIT, and are governed by
AIR's own terms.
