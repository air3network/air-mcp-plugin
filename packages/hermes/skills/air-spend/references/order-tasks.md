# Paying an accepted offer with an order task

An accepted Intent Network offer (the `air-intent` skill) comes with `handoff.order_task`: the order, already priced and capped at `max_total`. Spend pays it with an order task instead of a checkout: it creates the merchant's checkout, checks the merchant's actual total against `max_total` and the purchase instruction, and pays.

1. Call `spend_create_order_task` with `handoff.order_task` unchanged, adding `instruction_id` (an `ACTIVE` purchase instruction in its currency that covers `max_total`), `ucp.checkout.buyer`, and, for shipped goods, `ucp.checkout.fulfillment` with the shipping address. Ask the user for anything you lack. The answer is a task with `task_id` and `poll_after_ms`.
2. Read it with `spend_get_order_task` every `poll_after_ms` until it is `SUCCEEDED`, `FAILED` or `EXPIRED`. Only `SUCCEEDED` means paid. `RECONCILING` means not known yet: keep polling, and never submit again. Show the user every warning in `ucp.messages`.
3. `WAITING_FOR_INPUT`: the order waits for the user before `required_input.expires_at`. Ask them for what `required_input.types` names, then call `spend_continue_order_task` with `task_id`, a new `request_id`, `input_revision` (`required_input.revision`) and only that answer. It pays the same order, never a new one. Then keep reading the task.
   - `FULFILLMENT_SELECTION`: their shipping choice from `ucp.fulfillment`, for every group, as `ucp.fulfillment.methods[{id, groups[{id, selected_option_id}]}]`.
   - `PURCHASE_TERMS_CONFIRMATION`: a discount or quote was not applied or could not be checked. Show `ucp.messages`, `ucp.discounts` and `ucp.totals`, and send `accept_current_terms` true only with their explicit yes (or new codes in `ucp.discounts`).
   - `MERCHANT_ACTION`: give them `ucp.continue_url` to open on their own device; never open it yourself. Once they are done, send only `task_id`, `request_id` and `input_revision`.

- `SPEND_OUTCOME_UNKNOWN` on a submit or a continuation: send exactly the same request again, with the same `request_id`. Spend answers a repeat with the same task.
- `AMOUNT_LIMIT_EXCEEDED` and `AUTHORIZATION_LIMIT_EXCEEDED` are never paid with the same parameters, and a continuation cannot raise the total. Nothing was paid: tell the user, and submit a new order with a new `request_id` only after they approve the higher total under an instruction that covers it.
- `IDEMPOTENCY_CONFLICT`: this `request_id` was already used with other arguments. Resend the original request, or use a new `request_id`.
- `INPUT_REVISION_MISMATCH`: the order changed since the user saw it. Read it again and show them what changed. `INPUT_WINDOW_EXPIRED` or `TASK_NOT_WAITING_FOR_INPUT`: nothing was paid; read the task and follow its status.

The `air-intent` skill's payment reference has the whole flow from the handoff, including what to do when `order_task` is null.
