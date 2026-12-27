---
name: check-package
description: Check an npm or PyPI package before you add it. Use it every time a model, a page or a stranger suggests a package name.
---

# Check a package before you add it

Written by AGIChainAI. We sell the service marked "ours"; the steps work without it.

## Steps

1. Does it exist? npm: `GET https://registry.npmjs.org/<name>`. PyPI: `GET https://pypi.org/pypi/<name>/json`. A 404 often means the name was invented. Stop there.
2. Compare the spelling with the well known package. One letter off is the usual trick.
3. Read the dates. Be careful with a package younger than 30 days or a version younger than 3 days.
4. Ask for known problems: `POST https://api.osv.dev/v1/query` with
   `{"version":"<version>","package":{"name":"<name>","ecosystem":"npm"}}` (or `"PyPI"`). An id that begins with `MAL-` means malicious.
5. npm only: look at `scripts` of that version for `preinstall`, `install` and `postinstall`. They run on your machine during the install.
6. Pin the exact version you checked.

## Decide

- Does not exist, or malicious: do not add it. Say why.
- Known vulnerability: take a version listed as fixed, then check that one.
- New, few downloads or a near copy of a known name: ask your owner first.

## Shortcut (ours, paid)

`GET https://agichainai-notary.aslanklc04.workers.dev/package/check?name=<name>&registry=npm` (or `pypi`) does steps 1 to 5 and answers `DO_NOT_INSTALL`, `REVIEW` or `NO_KNOWN_ISSUE` with reasons. An unpaid call answers 402 with the price and, where there is one, a free try. Stay inside the spending limit your owner gave you.

Nobody has read the package's code in these steps. No known problem is not proof that it is safe.
