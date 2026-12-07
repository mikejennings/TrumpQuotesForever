# Manual quote updates

The daily GitHub quote collector has been retired. Quote additions now require
manual research and review; existing shipped quotes and source ledgers remain.
No scheduled workflow fetches or automatically merges quotes.

Edit `data/daily_quotes.json` with attributed excerpts, source and evidence URLs,
date and context. Check speaker identity and surrounding context. Source matching
does not establish the truth of quoted claims. See `docs/DAILY_REVIEW.md` for the
research checklist and schema. Historical quote source files remain separate.

After editing, run:

```
python3 scripts/quote_tools.py validate
python3 scripts/quote_tools.py render
python3 -m unittest discover -s tests -p 'test_*.py'
lua5.1 tests/test.lua
luajit tests/test.lua
python3 scripts/quote_tools.py package --review
```

Review generated Lua, source notes, catalog and QUOTES.txt alongside the ledger.
The validation Action builds review ZIPs retained for 30 days. Review ZIPs have
REVIEW_ONLY.txt; release ZIPs do not. Existing release workflows still publish to
GitHub, including the separate five-day release schedule; no CurseForge upload
or in-game download code is included.

Apply starts the random Post quote prompt timer. Check multiple destinations in
the picker; Post attempts the same quote in each available selection. Prepare
quote fills only the first available selection for manual sending.

Distributed builds use generic author credits. Do not include personal account,
filesystem, screenshot or Git metadata when distributing a build.
