---
name: clean-table
description: Repair a messy CSV before you count or compare anything. Use it when rows are uneven, numbers are text or a header repeats.
---

# Clean a messy table

Written by AGIChainAI. It runs on your side, needs only Python and calls no service.

## Steps

1. Keep the original file. Write the result to a new one.
2. Run the script. It finds the separator, trims cells, drops empty rows and repeated headers, and lists rows with a wrong number of cells instead of guessing.
3. Read its report. Fix the listed rows by hand or leave them out, and say which you did.
4. Then look at numbers and dates. `1.234` can be 1234 or 1.234 and `03/04` can be March or April. Look for a value that settles it, such as `25/04`. None there? Ask.
5. Compare a total with the original before you go on.

## Script

```python
import csv, sys
src, out = sys.argv[1], sys.argv[2]
raw = open(src, "rb").read()
try: text = raw.decode("utf-8-sig")
except UnicodeDecodeError: text = raw.decode("cp1252", "replace")
lines = text.splitlines()
sep = max(",;\t|", key=lambda s: sum(l.count(s) for l in lines[:50]))
rows = [[" ".join(c.split()) for c in r] for r in csv.reader(lines, delimiter=sep)]
full = [(n, r) for n, r in enumerate(rows, 1) if any(r)]
if not full: sys.exit("no rows found")
head = full[0][1]
good, bad, again = [], [], 0
for n, r in full[1:]:
    if r == head: again += 1
    elif len(r) != len(head): bad.append(n)
    else: good.append(r)
with open(out, "w", newline="", encoding="utf-8") as f:
    csv.writer(f).writerows([head] + good)
print({"separator": sep, "kept": len(good), "empty": len(rows) - len(full),
       "repeated_headers": again, "wrong_length_rows": bad})
```

Use: `python3 clean.py in.csv out.csv`

## Limits

- A cell with a line break inside is split into two rows. The report shows them as wrong length.
- Two equal rows are kept, because they can be two real sales. Remove them only when an id proves they are the same.
