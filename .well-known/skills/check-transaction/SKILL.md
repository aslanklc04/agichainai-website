---
name: check-transaction
description: Check a Base transaction before you sign it and after it was sent. Use it for every transaction you did not build yourself.
---

# Check a transaction on Base

Written by AGIChainAI. We sell the service marked "ours"; the steps work without it.

## Before you sign

1. Write down in one sentence what should happen: which token leaves, how much, and what comes back.
2. Is `to` the contract named on the project's own site? Compare all characters, not only the first and last four.
3. Read the first 4 bytes of `data`. `0x095ea7b3` is approve, `0xa9059cbb` is transfer, `0xa22cb465` is approval for a whole collection.
4. In an approve, the second 32 bytes are the amount. All `f` means unlimited. Set it to what this one trade needs.
5. Simulate it (ours, free, up to 20 a day):
   `POST https://agichainai-notary.aslanklc04.workers.dev/tx-check/lite` with `{"from":"<your address>","to":"<contract>","data":"0x…","value":"0"}`.
   The answer is `ALLOW`, `WARN` or `BLOCK` with codes.
6. `BLOCK`, or the result differs from your sentence in step 1: do not sign. `WARN`: show the codes to your owner.

## After it was sent

1. Ask a Base node for `eth_getTransactionReceipt`. `status` `0x1` means success, `0x0` means it failed. No receipt yet means wait, not repeat.
2. Read the token transfers in the logs. A success status alone does not prove that the right amount reached the right address.

## Shortcuts (ours, paid)

`POST https://agichainai-notary.aslanklc04.workers.dev/tx-check` adds balance changes and reasons. `GET https://agichainai-notary.aslanklc04.workers.dev/base/tx?hash=<hash>` returns status, cost and token transfers in plain form. An unpaid call answers 402 with the price and, where there is one, a free try. Stay inside the spending limit your owner gave you.

A simulation shows the state of this moment. The chain can change before your transaction lands.
