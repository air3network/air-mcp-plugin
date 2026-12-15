# Cards, spending limits and authorizations

## Cards

Read the wallet with `spend_get_account_state` whenever the user asks about their cards, and before you pay with a card they named. Never answer from an earlier result: they can change their cards at any time. `ready` can be true for a wallet with only a credit balance. If `paymentMethods` has no entry with `cardScheme` or `cardLastFour`, the user has no card to pay with.

- **Pay one purchase with another card:** pass its `paymentInstrumentId` to that checkout. Do not change the default.
- **Change the default card:** only when the user asks. Read the wallet, match their words to exactly one card by brand and last four digits (ask if none or several match), and call `spend_set_default_card` with its `paymentInstrumentId`.
- **Add, replace or remove a card:** call `spend_start_payment_method_action` and give the user the link to open on their own device. In the same turn, wait with `spend_get_operation` and `maxWaitSeconds` 50, and again while it still returns `REDIRECT_USER` (about 5 minutes in all), before you ask the user. When it succeeds, read the wallet again.
- **Pay with a card that is not in the wallet yet:** do not add it this way. Create the purchase instruction with `cardSetup` `NEW_CARD`, which adds the card and approves the purchase in one step.

## Spending limits

`spend_get_risk_rules` returns the user's spending limits and risk controls. It is the only source of their values.

To change them, call `spend_start_risk_rules_action` and give the user the link to open on their own device. Wait with `spend_get_operation` as for cards. Then read `spend_get_risk_rules` again: the operation may not report a change, and the user may have saved nothing.

## Purchase instructions

A purchase instruction is the user's approval to spend up to a limit. A checkout pays only under an `ACTIVE` one that covers it. Creating one is step 3 of SKILL.md.

- `spend_list_spendable_instructions` lists the user's `ACTIVE` instructions for a card. Use it to show them their authorizations, or to check that one covers a budget they gave. Never pick one to pay with: a checkout finds its own.
- `spend_get_instruction` reads one instruction. Only status `ACTIVE` allows spending. `CREATED` and `PENDING` mean the user has not approved it yet.
- A recurring instruction (`isRecurring`) is refused on a Mastercard. Use a one-time payment on Mastercard, or a Visa card.

## Payment approval credential

`spend_get_instruction_vc` returns a payment approval credential for an `ACTIVE` instruction with a single mandate: an SD-JWT VC carrying an AP2 Open Payment Mandate, signed by Spend and bound to this agent's key. Check the status with `spend_get_instruction` first. Never set `agent_public_key` yourself: `spend_create_purchase_instruction` sends it.

To tie the credential to a purchase, pass your own reference as `clientReferenceId` when you create the instruction. It cannot change later, so send the same value if you retry with the same `requestId`.
