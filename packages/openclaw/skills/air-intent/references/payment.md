# From the handoff to a paid order

`intent_accept` returns `handoff`, the accepted quotation:

- `rail`: `ucp` (Spend can pay it) or `checkout_url` (a merchant checkout page)
- `endpoint`, `quote_id`, `checkout_url`, `merchant`
- `currency`, `max_total` (the total the agreement locked, in minor units), `due_now`
- `line_items`, `totals`, `discounts`, `attribution`, `fulfillment`
- `payment_term`: `null` when everything is due now, otherwise the selected term and its schedules
- `instruction_id`: the purchase instruction passed to `intent_accept` as `instructionId`, or `null`
- `order_task`: the request for `spend_create_order_task`, or `null` when Spend's order task cannot pay this quotation

If `handoff.max_total` is not the total the user just approved, stop and tell the user. Do not pay. A newer price from the merchant is a new offer.

## `order_task` is not null: pay with Spend

Call `spend_create_order_task` with `handoff.order_task` unchanged, adding:

- `instruction_id`: the user's `ACTIVE` purchase instruction, in `handoff.currency` and covering `handoff.max_total` (`spend_list_spendable_instructions`; on a funded intent, the badge's instruction). If there is none, set one up with `spend_create_purchase_instruction` for `max_total` and have the user approve it first. Passing `instructionId` to `intent_accept` puts it in the handoff for you.
- `ucp.checkout.buyer`: the user's `email`, `first_name`, `last_name` and `phone_number` (E.164).
- When `handoff.fulfillment.requires_shipping` is true, `ucp.checkout.fulfillment`: `{methods: [{type: "shipping", destinations: [the address, with the recipient's first_name, last_name and phone_number]}]}`. The quotation's shipping option, if any, is already in `ucp.fulfillment_option_ids`.
- Any line-item fields the merchant needs that the quotation does not carry (such as Superlogic's `com.superlogic.travel.travelers` beside `item`).

Ask the user for any detail you lack in one message, and never invent one. These go only to Spend: never put personal data in the intent or in a message to the merchant.

Then read the task with `spend_get_order_task` every `poll_after_ms` until it is `SUCCEEDED`, `FAILED` or `EXPIRED`. Only `SUCCEEDED` means paid; tell the user what `result` says was paid. Show the user every warning in `ucp.messages`.

`WAITING_FOR_INPUT` means the order waits for the user before `required_input.expires_at`. Ask them for what `required_input.types` names, then answer with `spend_continue_order_task`, which pays the same order, never a new one:

- `FULFILLMENT_SELECTION`: a shipping choice from `ucp.fulfillment`, one per group (a checkout that ships in several parcels has several groups).
- `PURCHASE_TERMS_CONFIRMATION`: a discount or quote was not applied or could not be checked. Show `ucp.messages`, `ucp.discounts` and `ucp.totals`; accept the current terms only with the user's explicit yes, or stop.
- `MERCHANT_ACTION`: give the user `ucp.continue_url` to open on their own device; never open it yourself.

- Keep the request you assembled. If the submit returns `SPEND_OUTCOME_UNKNOWN`, send exactly that again, with the same `request_id`. Never rebuild it from a later `intent_accept`: its `order_task` can differ.
- An unknown outcome (`SPEND_OUTCOME_UNKNOWN`, or `RECONCILING`, which means keep polling) is never a failure: start no new task and give no checkout page until it resolves.
- If the task fails or a submit is refused, tell the user and whether money moved (`payment.paid_amount`). A new attempt needs a new `request_id` (the handoff's with `-2` appended, then `-3`) and the user's yes to what changed: a higher total for `AMOUNT_LIMIT_EXCEEDED` or `AUTHORIZATION_LIMIT_EXCEEDED`, which Spend never pays with the same parameters.

## `order_task` is null, or the order task failed

A `checkout_url` (`handoff.checkout_url`, on either rail) is paid by the user themselves on that page. You never pay it and never enter card details. Give the user the page and the locked total (`handoff.max_total` in `handoff.currency`, converted to major units), and tell them to stop if the page's total differs. Otherwise the intent stays open: accept another offer.

`order_task` is also null when `payment_term` has payments due later: Spend's order task pays only the whole total now.

## Amounts

`handoff.max_total`, `handoff.due_now` and line-item amounts are integers in ISO 4217 minor units, and so is `spend_create_order_task`. Convert only where a tool asks for a major-unit decimal string (such as `spend_create_purchase_instruction`'s `amountLimit`), and only once:

- Two-decimal currencies (`HKD`, `USD`, `EUR`, `SGD`, `GBP`): divide by 100 (`2200` is `"22.00"`).
- Zero-decimal currencies (`JPY`, `KRW`): no change (`2200` is `"2200"`).
- Three-decimal currencies (`BHD`, `KWD`): divide by 1000.

Passing minor units straight through where major units are required charges 100 times the price.

## After paying

Only after the order task `SUCCEEDED`:

- Call `intent_decline` with `reason` `chose-another` for each id in `other_offers`.
- Call `intent_fulfil` with `d`.

If the payment fails, leave the other offers and the intent open so the user can accept another offer. Refunds and payment problems go through `air-spend`, not the Intent Network.
