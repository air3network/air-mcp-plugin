# Refunds

Refunds and payment problems go through Spend's refund and operation tools. A refund moves money back to the user's card, so it needs the user's yes like a payment does.

## 1. Prepare the refund

Call `spend_start_refund` with the paid order's `orderId`. Leave out `amount` to refund everything that is left. Pass an amount in minor units to refund part of it. This submits nothing. It checks that the order can be refunded and returns an operation whose `next_action` is `CONFIRM`.

Show the user the order and the amount to refund, and ask them to confirm.

## 2. Submit it

After the user's yes, call `spend_execute_refund` with `operationId`, `actionId` and `expectedRevision` from that `CONFIRM`. Call it once per confirmation.

- If the result is still undecided, read it with `spend_get_operation`. Do not call `spend_execute_refund` again.
- Error `SPEND_OUTCOME_UNKNOWN`: Spend may have refunded it. Never call `spend_execute_refund` again. Read the operation with `spend_get_operation`.

## 3. Check on it later

`spend_get_refund` reads one refund by its exact refund id. It never submits or retries anything.
