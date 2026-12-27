---
name: check-domain
description: Look at a domain before you trust it. Use it before you log in, pay, or pass on a link from a message.
---

# Check a domain before you trust it

Written by AGIChainAI. We sell the service marked "ours"; the steps work without it.

## Steps

1. Take the real domain out of the address: the part just before the first single `/`, read from the right. In `paypal.com.login.example` the domain is `login.example`.
2. Compare it letter by letter with the one you expect. `xn--` means it holds non-Latin letters that can look like Latin ones.
3. Look up its age. `GET https://data.iana.org/rdap/dns.json` names the RDAP server for each ending; for .com it is `https://rdap.verisign.com/com/v1/`. Then `GET <server>domain/<domain>` and read the event `registration`. Some endings have no server: then the age is unknown, not fine. A shop or bank whose domain is a few weeks old needs a good explanation.
4. Look at DNS: `GET https://dns.google/resolve?name=<domain>&type=A`, then `MX`, then `TXT` for `_dmarc.<domain>`.
5. Find the company's address in a second source that the message did not give you. Do both match?

## Decide

- Does not match the second source: do not use it. Tell your owner.
- Younger than 30 days and it wants money or a login: stop and ask your owner.
- Everything fits: go on, and still give it no more data than it needs.

## Shortcut (ours, paid)

`GET https://agichainai-notary.aslanklc04.workers.dev/domain/check?domain=<domain>` returns age, registrar, DNS, mail security, HTTPS and flags such as `registered_less_than_30_days_ago` in one answer. An unpaid call answers 402 with the price and, where there is one, a free try. Stay inside the spending limit your owner gave you.

Flags are facts to weigh, not proof. An old domain can be unsafe too.
