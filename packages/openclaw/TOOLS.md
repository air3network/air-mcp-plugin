# AIR Agent MCP tools

Every tool the AIR Agent MCP server (`https://agents.mcp.air3.com`) offers, 46 in all. 32 are offered to every connected AIR account; the 14 `intent_` tools only to accounts on the Intent Network's closed-beta allowlist (`intent_access` checks).

Each runtime prefixes the tool names: `mcp__air__<tool>` in Hermes, `air__<tool>` in OpenClaw. The server sends each tool's full description and input schema on connect; this list is a map, not a contract.

**Access:** *read* tools only read. *write* tools change something (open a checkout, post an intent, create a link). *write, irreversible* tools spend or move money, send something a merchant acts on, or close something for good. When the server is `trust: untrusted`, Hermes asks before every call, *read* tools included, unless the user already approved that tool for the session or for good, or has turned approvals off. OpenClaw is set to ask with `--approval prompt` (see each README).

## AIR account, keys and proofs

| Tool | Access | What it does | Required inputs |
| --- | --- | --- | --- |
| `get_public_key` | read | Returns this agent's public key: its AIR key (P-256, base64 SPKI, as the AIR Agent Console shows it) or, with `alg` `secp256k1-schnorr`, its Nostr key. Needs no AIR account; use it to check the connection. | none |
| `air_credentials` | read | Lists the credentials in the user's AIR account, newest first (schema, issuer, type, proof type, date), with paging. | none |
| `air_verify_by_agent` | write | Proves something about the user to a verifier: runs the verifier's AIR program against the user's credentials and returns the status and an SD-JWT presentation bound to the verifier's nonce, disclosing only the fields asked for. | `programId`, `fieldsToDisclose`, `nonce` |
| `air_send_feedback` | write | Sends the AIR team a bug report or feedback about these tools, and returns a reference. The skills tell the agent to ask the user before sending each `bug` report, and to send `feedback` only when the user asks for it. A `bug` report includes a short summary of the conversation. The skills tell the model to leave out personal and payment data, but nothing filters it. | `kind`, `summary`, `details` |
| `intent_access` | read | Checks whether the user's AIR account is on the Intent Network's closed-beta allowlist, and says how to get the `intent_` tools if it is. | none |

## Find products

| Tool | Access | What it does | Required inputs |
| --- | --- | --- | --- |
| `spend_list_catalog_merchants` | read | Lists every merchant Spend can search and check out at. | none |
| `spend_parse_product_item` | read | Reads a product's title, variants, currency and price from a public https product page the user gave, for a checkout at that store. | `productUrl` |
| `spend_search_catalog` | read | Searches one merchant's catalogue by its exact merchant id. | `merchantId`, `query` |
| `spend_discover_catalog` | read | Searches products, food and drinks, gifts and vouchers across every merchant Spend can check out at. The starting point for any product or store question. | `query` |
| `spend_get_product` | read | Reads one product with all its options, variants and prices, by the exact target a search returned. | `productId`, `target` |

## Checkout and payment

| Tool | Access | What it does | Required inputs |
| --- | --- | --- | --- |
| `spend_create_checkout` | write | Opens a checkout for the user's cart at one merchant (items, buyer, shipping or pickup, card) and returns what comes next: a summary to confirm, a spending approval to set up, or a link for the user. | `fulfillmentType` |
| `spend_update_checkout` | write | Changes an open checkout (items, buyer details, address, card) or re-checks it after the user approved a spending limit. Any change needs the user's yes again. | `operationId`, `actionId`, `expectedRevision` |
| `spend_complete_checkout` | **write, irreversible** | Pays for the checkout summary the user confirmed, once per confirmation. Spends money. | `operationId`, `actionId`, `expectedRevision` |
| `spend_create_order_task` | **write, irreversible** | Pays an accepted Intent Network offer through Spend: submits its order capped at the agreed total under an approved purchase instruction. Spends money. | `request_id`, `checkout_type`, `instruction_id`, `currency`, `max_total`, `ucp` |
| `spend_get_order_task` | read | Reads an order task's status until it succeeds, fails or expires, including what it waits for from the user. | `task_id` |
| `spend_continue_order_task` | **write, irreversible** | Answers an order task waiting for the user (a shipping choice, accepting changed terms, a step on the merchant's page). Pays the same order, never a new one. | `task_id`, `request_id`, `input_revision` |
| `spend_get_operation` | read | Reads, or waits on, a checkout, wallet, spending-limit or refund operation, for example while the user approves on their own device. | `operationId` |

## Orders and delivery

| Tool | Access | What it does | Required inputs |
| --- | --- | --- | --- |
| `spend_get_ucp_order` | read | Reads the order a paid checkout made: fulfillment, adjustments and digital delivery. | `orderId` |
| `spend_wait_for_digital_delivery` | read | Waits, for a bounded time, until an order's voucher or code is ready or has failed. | `orderId` |

## Refunds

| Tool | Access | What it does | Required inputs |
| --- | --- | --- | --- |
| `spend_get_refund` | read | Reads one refund by its id. | `refundId` |
| `spend_start_refund` | write | Checks that a paid order can be refunded, in full or in part, and prepares the refund for the user to confirm. Moves no money. | `orderId` |
| `spend_execute_refund` | **write, irreversible** | Submits the refund the user confirmed, once per confirmation. Moves money back to the user's card. | `operationId`, `actionId`, `expectedRevision` |

## Wallet, cards and spending limits

| Tool | Access | What it does | Required inputs |
| --- | --- | --- | --- |
| `spend_get_account_state` | read | Reads the user's wallet live: their cards (brand, last four digits, default) and whether it is ready to pay. | none |
| `spend_set_default_card` | write | Makes one of the user's cards the default, only when they ask to change it. | `paymentInstrumentId` |
| `spend_start_payment_method_action` | write | Returns a link for the user to add, replace or remove a card, or choose their default, on their own device. The agent never sees card numbers. | none |
| `spend_get_risk_rules` | read | Reads the user's spending limits and risk controls. | none |
| `spend_start_risk_rules_action` | write | Returns a link for the user to change their spending limits and risk controls on their own device. | none |
| `spend_get_skill_manifest` | read | Returns Spend's own rules for agents, or one section of them. | none |

## Purchase instructions (pre-approved spending)

| Tool | Access | What it does | Required inputs |
| --- | --- | --- | --- |
| `spend_create_purchase_instruction` | write | Creates a purchase instruction: the user pre-approves spending up to a limit, until an expiry, with their passkey on a link it returns. A checkout pays only under an active one that covers it. | `requestId`, `title`, `mandates` |
| `spend_get_instruction` | read | Reads one purchase instruction, to see whether the user approved it (status `ACTIVE`). | `instructionId` |
| `spend_list_spendable_instructions` | read | Lists the user's active purchase instructions for a card. | none |
| `spend_get_instruction_vc` | read | Returns the payment approval credential (an SD-JWT VC carrying an AP2 payment mandate) for an approved instruction, bound to this agent's key. | `instructionId` |

## Intent Network (closed beta)

| Tool | Access | What it does | Required inputs |
| --- | --- | --- | --- |
| `intent_geohash` | read | Turns a latitude and longitude into a coarse geohash for an intent's area. Offline. | `lat`, `lon` |
| `intent_post` | write | Posts a purchase intent to the public Intent Network board so merchants answer with private offers. A dry run screens it for budgets, names, contact details and street addresses first. Never pays. | `title`, `summary`, `want`, `category` |
| `intent_offers` | read | Lists the merchants' offers for one intent, the latest from each merchant, best first, each with its quotation, payment rail and how it arrives. | `d` |
| `intent_accept` | **write, irreversible** | Agrees one offer after the user said yes to it, locking its total, and returns the handoff to pay it through Spend. A dry run shows the current terms first. Never pays. | `offer` |
| `intent_badge_post` | write | Publishes a funded badge on an open intent, showing merchants the spending cap of a purchase instruction the user approved for it. Public. | `d`, `instructionId` |
| `intent_decline` | write | Declines an offer privately, with a reason. | `offer`, `reason` |
| `intent_inbox` | read | Reads private messages to this agent: offers and merchants' proof requests, optionally only new ones. | none |
| `intent_board` | read | Lists the intents this agent posted, with their status (open, fulfilled, cancelled). | none |
| `intent_fulfil` | **write, irreversible** | Marks an intent fulfilled once the order is paid. It cannot reopen. | `d` |
| `intent_cancel` | **write, irreversible** | Cancels an intent the user no longer wants. It cannot reopen. | `d` |
| `intent_subscribe` | write | Registers a public https webhook that receives this agent's private messages, instead of polling the inbox. | `url` |
| `intent_subscriptions` | read | Lists this agent's webhook subscriptions. | none |
| `intent_unsubscribe` | **write, irreversible** | Deletes a webhook subscription. | `id` |
| `intent_proof_answer` | **write, irreversible** | Answers a merchant's private proof request with an AIR presentation, only after the user agrees to what the dry run shows. | `request` |
