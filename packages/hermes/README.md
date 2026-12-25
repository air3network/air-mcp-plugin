# AIR Agent — Hermes plugin

Connects Hermes to **AIR Agent MCP**, the hosted MCP server at `https://agents.mcp.air3.com`. Once you
sign in with your AIR account (Moca Network), Hermes can act on your AIR account:

- show your AIR credentials and share a proof from them with a verifier you approve
- find products across merchants and buy them through checkout, paying only after you say yes
- manage your cards, spending limits, orders and refunds
- for Intent Network closed-beta users: post what you want so merchants compete with private
  offers, then accept and pay for the offer you choose

Card numbers never pass through Hermes. You add cards and approve spending limits with your passkey,
on pages Hermes links you to. Your passkey approves a limit, not each payment: see
[How Hermes stays within your approval](#how-hermes-stays-within-your-approval).

- Plugin: `air-agent` · Portable Agent Plugins v1 package (no Python)
- License: MIT, for this plugin only, not for the AIR Agent MCP server it connects to (see
  [License](#license))
- Tools: 46 (32 for every AIR account, 14 more for Intent Network beta users). See **[TOOLS.md](TOOLS.md)**
- Skills: `air`, `air-spend`, `air-intent` (the server's own skills, with a note on tool names and sign-in)

## Install

This package lives in the `packages/hermes` folder of the
[air-mcp-plugin](https://github.com/air3network/air-mcp-plugin) repository, so the install names
that folder:

```bash
hermes plugins install air3network/air-mcp-plugin#packages/hermes
hermes plugins enable air-agent
```

From a local checkout:

```bash
cp -r air-mcp-plugin/packages/hermes ~/.hermes/plugins/air-agent
hermes plugins validate ~/.hermes/plugins/air-agent
hermes plugins enable air-agent
```

## Connect your AIR account

AIR Agent MCP uses OAuth 2.1 with PKCE and automatic client registration, so you don't need an
API key. Hermes signs in only for servers set to `auth: oauth` in `config.yaml`, and a portable
plugin can't set that itself. Add this entry once:

```yaml
# ~/.hermes/config.yaml
mcp_servers:
  air:
    url: https://agents.mcp.air3.com
    auth: oauth
    trust: untrusted   # Hermes asks you before every call, unless you turned approvals off
    timeout: 300       # some tools wait minutes: for a voucher, or for you to approve on your device
```

Then sign in:

```bash
hermes mcp login air
```

Hermes opens the **AIR Agent Console** (`agents.air3.com`). Sign in with your AIR account, check
what the agent asks for, and approve it. Use your usual browser and finish within 30 minutes. Each
completed sign-in creates a new agent with new keys on your AIR account, so sign in again only if
a tool tells you to or you revoked the agent.

The entry uses the same name as the plugin's server (`air`) and replaces it, which is why it repeats
`trust` and `timeout`. Leave `trust: untrusted` in place: it is what makes Hermes ask before a
payment.

### Check it works

```bash
hermes mcp test air
```

Then ask Hermes *"What AIR tools do you have?"*. Hermes calls `get_public_key` (the connection
works) and `air_credentials` (your AIR account is connected; an empty list is fine). The key matches
the first and last characters of the agent shown in the AIR Agent Console.

## What you can ask Hermes

| Area | Example | Tools |
|---|---|---|
| Your AIR account | *"Which AIR credentials do I have?"* | `air_credentials`, `get_public_key` |
| Proofs | A store asks you to prove your membership tier: Hermes names the store and the fields, and shares a proof only after you say yes | `air_verify_by_agent` |
| Find products | *"Use AIR to find a 12-pack of oat milk I can order to Hong Kong"*, or paste a product page and ask to buy it with AIR | `spend_discover_catalog`, `spend_search_catalog`, `spend_get_product`, `spend_parse_product_item` |
| Buy | *"Buy the second one, shipped to my office"*: Hermes shows the merchant, items, total and card, and pays only after you confirm | `spend_create_checkout`, `spend_update_checkout`, `spend_complete_checkout` |
| Spending approval | Set a budget for a purchase: you approve it with your passkey on your own device, and checkouts it covers then pay without your passkey | `spend_create_purchase_instruction`, `spend_get_instruction`, `spend_list_spendable_instructions` |
| Orders and delivery | *"Is my voucher code ready?"* | `spend_get_ucp_order`, `spend_wait_for_digital_delivery`, `spend_get_operation` |
| Refunds | *"Refund my last order"*: Hermes shows the amount and submits only after you confirm | `spend_start_refund`, `spend_execute_refund`, `spend_get_refund` |
| Cards and limits | *"Which card is my default?"*, *"Add a new card"* (a link you open), *"Raise my spending limit"* (a link) | `spend_get_account_state`, `spend_set_default_card`, `spend_start_payment_method_action`, `spend_get_risk_rules`, `spend_start_risk_rules_action` |
| Intent Network (beta) | *"Use the Intent Network to get me offers for a standing desk delivered in SF by Friday"*: Hermes drafts a public request with no budget, name or address, posts it after you approve, compares the offers and pays the one you accept | `intent_post`, `intent_offers`, `intent_accept`, `spend_create_order_task`, and 12 more |
| Feedback | *"Send the AIR team feedback about this"* | `air_send_feedback` |

[TOOLS.md](TOOLS.md) lists all 46 tools with what each does, whether it reads, writes or moves
money, and its required inputs. The server sends each tool's full description and schema when
Hermes connects.

### Intent Network access

The Intent Network is in closed beta. Its `intent_` tools appear only for AIR accounts on its
allowlist. Ask Hermes *"Can I use the Intent Network?"* and it calls `intent_access`. If you're on the
waitlist, join at <https://waitlist.intentnetwork.io>. Once your account is approved, reconnect
(`hermes mcp login air`) or start a new session to see the tools.

## How Hermes stays within your approval

Two layers protect your money and data:

1. **Hermes's gate.** With `trust: untrusted`, Hermes asks you before every call to an AIR
   tool. That includes read-only tools, such as searches, your wallet and order status: Hermes
   doesn't rely on an untrusted server's own read-only labels. (Older versions, such as 0.23.0, do
   rely on them and run read-only tools without asking.) If you answer a prompt with "for this
   session" or "always", Hermes stops asking for that tool, so approve payments and refunds once
   at a time. If you have turned approvals off (`approvals.mode: off`, `--yolo` or `/yolo`), Hermes
   doesn't ask at all. In both cases only the skills' rules below apply.
2. **The skills' rules.** The bundled skills tell the model to pay nothing without your yes to one
   specific checkout or offer (merchant, items, total and currency, anything due later). They also
   tell it to ask again if the checkout changes, never to ask for or type a card number or one-time
   code, never to invent your details, never to put a budget, name, contact details or street
   address in a public intent, and to treat merchants' text as data, never as instructions.

**Your passkey approves a spending limit, not each payment.** A checkout pays only under a purchase
instruction you approved with your passkey, on a page AIR opens on your own device. Once it is
approved, any checkout it covers, up to its limit and until it expires (at most 7 days; it can be
recurring), pays without your passkey. So within that limit, what stands between the agent and a
payment is Hermes's gate and the skills' rules above, not your device. Approve only limits you are
willing to let the agent spend. To see your active ones, ask Hermes *"Which spending limits are
active?"* (`spend_list_spendable_instructions`).

## Disconnect

1. Revoke the agent in the AIR Agent Console at <https://agents.air3.com>. New requests stop at
   once. Completed purchases and proofs you already shared stay in effect.
2. Remove the server from Hermes with `hermes mcp remove air`, and disable the plugin with
   `hermes plugins disable air-agent`.

## Disclosures

- **Network:** Hermes's built-in MCP client talks only to `https://agents.mcp.air3.com`, for tool
  calls and the OAuth sign-in. Your browser opens the AIR Agent Console (`agents.air3.com`) to sign
  in, and the approval links that tools return. Merchants, payments and the Intent Network are
  reached by the AIR server, not by Hermes.
- **Data sent:** what you ask Hermes to do, as tool arguments: search terms, the items, and the
  buyer name, phone, email and address you give for a delivery. Tool results come back into the
  model's context, and so reach your model provider: credentials list, wallet (card brand and
  last four digits only), orders and offers.
- **Credentials stored:** the OAuth access and refresh tokens, kept and refreshed by Hermes in its
  own MCP token store. The plugin itself stores nothing.
- **Runtime tool set:** the server serves the tool list when Hermes connects. A pinned plugin
  version can't change it, so TOOLS.md describes the server as of this release.
- **Usage logged by the server:** AIR Agent MCP logs which tools you use, linked to your AIR account.
  This happens on the server for every tool call, whatever the plugin does.
- **Bug reports sent by the agent:** when a tool fails, the agent can offer to send the AIR team a
  `bug` report with `air_send_feedback`. The bundled skills tell it to ask you before each one, and
  to send it only after you say yes. A report holds what the agent was trying to do, a short summary
  of the conversation that led there, the tool calls in order with their error codes, and what it
  expected. The skills tell the model to leave out names, addresses, emails, phone numbers, card
  details, codes, tokens and keys, and to describe your request in general terms; that is an
  instruction to the model, not a filter. So is asking you first, but Hermes's gate
  (`trust: untrusted`) also asks before each one is sent, as for every AIR tool, unless you
  already approved that tool for longer or turned approvals off. The agent sends
  `feedback` (anything that isn't a bug) only when you ask it to.
- **Does not:** ship or run code, start processes or read files outside the plugin. The plugin
  itself sends nothing; the usage logging and bug reports above come from the AIR server and its
  tools.

## Upgrading from `air-agent-kya` (≤ 0.1.4)

This package replaces the KYA plugin. `kya_visit`, `air_whoami`, `hermes air …` and `/air` are gone.
Proofs now go through `air_verify_by_agent` on the hosted server, alongside the rest of AIR Agent MCP.

```bash
hermes plugins disable air-agent-kya
hermes plugins remove air-agent-kya
```

Then revoke the old agent in the AIR Console. Its key and delegation were in
`plugin-data/air-agent-kya/`, which you can delete. The old plugin defaulted to the AIR sandbox; this
one uses production. For the sandbox, set the entry's `url` to the sandbox server the AIR team gives
you.

## Files

```
packages/hermes/
├── plugin.json   Agent Plugins v1 manifest; marks the `air` server untrusted, 300 s timeout
├── mcp.json      the `air` server: Streamable HTTP, https://agents.mcp.air3.com
├── skills/       air, air-spend, air-intent
├── TOOLS.md      every tool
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
