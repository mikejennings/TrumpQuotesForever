# Trump Quotes Forever — 0.8.11

Targets **WoW: Forever 1.60.1, Interface 16001**, not Retail or Classic Era.
No libraries required. 1,086 sourced Trump quotes and nickname fragments, selected randomly without
immediate repeats. The optional timer shows a Post quote button after a random 10–20 minute wait.

## Downloads and releases

The **Publish WoW Forever addon** Action creates a GitHub Release containing an
install-ready `TrumpQuotesForever-VERSION.zip`, its SHA-256 checksum, and
`release.json` identifying the package as the **Forever** flavor (Interface 16001).
Download that ZIP from the release Assets. GitHub's automatic source ZIP/tar.gz
archives are development snapshots, not the install package.

The repository and release downloads are public. Share the install ZIP or the
latest release link from the repository’s Releases tab.

To publish an approved version, open **Actions → Publish WoW Forever addon →
Run workflow**, choose **main**, enter the TOC version, and explicitly confirm
publication. Tests and package checks run before a separate publishing job gets
write permission. Existing release assets are not overwritten. Other branches,
ordinary pushes and PR merges do not trigger publication.
The five-day workflow publishes automatically and the manual Action remains an
optional override. Releases publish exclusively to GitHub; no CurseForge token
or approval is required.

## Install

Copy the `TrumpQuotesForever` folder directly into your **Forever client's**
`Interface/AddOns` folder. The resulting path must be
`Interface/AddOns/TrumpQuotesForever/TrumpQuotesForever.toc`.
Restart the client if it was running, then enable the addon on character selection.

## Settings window

Click the **TQ button beside the minimap**, or open **Settings → AddOns →
Trump Quotes Forever**. You can also type `/tq` or `/tq settings` to open it.

- Check one or more destinations: Guild, Party, Raid, Say, Yell, and joined
  channels such as General or Trade. The picker stays open while you check items.
  Saved channels remain listed after leaving so you can uncheck them.
- Enter minimum and maximum minutes, from 1 to 1440. Decimals are allowed.
- Click **Apply** or **Start timer** to save and begin waiting for a quote.
  Changing the channels or interval while running starts a new wait.
- When the prompt appears near the top of the screen, click **Post quote** to
  attempt the same quote in every available selected channel, or **Skip**. Either starts a new wait.
- **Stop timer** stops immediately, even if the fields contain invalid edits.
- **Preview quote** shows a quote locally. **Prepare quote** uses your saved
  first available destination and fills the chat editor so you can press Enter yourself.

Closing the window discards unapplied edits. Opening settings never starts the
timer or posts a quote. The status shows the saved channels and their availability, whether the timer is running or blocked by the client, and the time
remaining until the next check for a quote prompt.

## Commands

- `/tq` or `/tq settings`: open settings.
- `/tq preview`: show a random quote only to you.
- `/tq post`: attempt the same quote in every available saved channel.
- `/tq prepare`: fill the first available saved channel’s chat editor; review and press Enter yourself.
- `/tq start`: start the random timer for the **Post quote** prompt.
- `/tq stop`: stop immediately.
- `/tq interval 10 20`: set the random interval in minutes (1–1440).
- `/tq channels Guild,General,Party`: replace the saved selections with a comma-separated
  list. `/tq channel General` still selects just General. Use exact base names
  (localized names for numbered channels); use `/chatlist` to check them.
- `/tq status`: show timer, channels, and interval settings.

Settings and the Start/Stop choice persist across login and `/reload`. An enabled
timer begins a fresh random wait after loading. First-time installs stay off
until you click Apply or Start timer.
There is a 60-second cooldown between quote batches; all destinations share it. Timed prompts skip AFK,
instances, and checks where no selected channel is available.
Unavailable selections are skipped without preventing other selections from sending. The channel ID is looked up for every attempt so
the addon follows General as you change zones. It never auto-joins channels.

## Client restrictions and current limits

Forever's generated API marks `C_ChatInfo.SendChatMessage` as restricted. The timer
shows the prompt, and clicking **Post quote** attempts the send. An API error or an
addon blocked/forbidden event stops the timer for the session. No successful API
return proves delivery: server throttles, chat permissions, or silent rejection
may still prevent messages. `/tq prepare` is the manual-send fallback and also
needs an in-game check on your build. No restriction bypass is included.

Verified locally with Lua 5.1-compatible code and mocked WoW APIs; **not yet tested
inside Forever**. Check loading, the minimap launcher, Settings → AddOns, the channel picker,
Apply/Start/Stop, the timed Post quote and Skip buttons, `/tq post`, `/tq prepare`,
and zone changes in the client. If the addon is marked out of date, compare
its interface number with `/dump select(4, GetBuildInfo())`.

## Manual quote updates and review

The daily quote-collection Action has been removed. Quotes are maintained manually;
existing quotes and their source ledgers are preserved. Nothing fetches or merges
new quotes on a schedule. Validation and review packaging still run for PRs.

A separate Action publishes changed main content approximately every five days,
using a versioned install ZIP, checksum and Forever metadata. Publication uses
GitHub's short-lived workflow token; no paid AI key or running Mac is required.
There is no CurseForge publication step.

See [the daily research and reviewer guide](TrumpQuotesForever/UPDATE_GUIDE.md) for the source
policy, limitations, record schema, commands, and human approval steps.
The JSON ledger is `data/daily_quotes.json`; `DailyQuotes.lua` and the complete
catalog are generated. [Daily source notes](TrumpQuotesForever/DAILY_SOURCES.md)
identify newer entries. Historical source files remain separate.

Distributed builds use anonymous credits. Existing Git history is kept;
no claim is made that GitHub account ownership or previous shared ZIPs are anonymous.

## Development

Edit `TrumpQuotesForever/Quotes.lua`, `TrumpQuotesForever/MoreQuotes.lua`, or
`TrumpQuotesForever/InsultQuotes.lua`, or `TrumpQuotesForever/ArchiveQuotes.lua` to change the quote pool. Keep complete
messages below 256 bytes. The pool includes false or unsupported claims, unusual
phrasing, jokes, and boasts; inclusion does not mean every entry is a lie.
Read [all 1,086 entries](TrumpQuotesForever/QUOTE_CATALOG.md).
For just the quotes, use [QUOTES.txt](TrumpQuotesForever/QUOTES.txt). The quote generator keeps it current, with one quote per line.
See [QUOTE_SOURCES.md](TrumpQuotesForever/QUOTE_SOURCES.md) for the dates, sources,
and context for every entry. Excerpts preserve words, with normalized typography
and punctuation; some deliberately begin or end mid-sentence.

Entries 121–200 have their own [insult source ledger](TrumpQuotesForever/INSULT_SOURCES.md)
and machine-readable `INSULT_SOURCES.json`, including original post URLs and IDs.
Twenty of these are standalone nickname fragments. Heidi Cruz's entry quotes
Trump's own threat; the source notes describe the separate photo comparison he
reposted. This is an expanding collection, not an exhaustive archive of his remarks.

The archive expansion adds 812 short post excerpts, documented individually in
[ARCHIVE_SOURCES.md](TrumpQuotesForever/ARCHIVE_SOURCES.md) and `ARCHIVE_SOURCES.json`.
The full pool now has 1,086 entries. These are sourced remarks and accusations;
the source ledger describes archive coverage and verification limits.

Run `lua tests/test.lua` from this directory. The tests cover behavior under mocked
APIs, not actual permissions or delivery inside the game.

API references (multi-channel changes also need live Forever testing):

- [Forever client API notes and tested interface number](https://github.com/xIGBClutchIx/ForeverPlusPlus/blob/main/docs/forever-api.md)
- [Forever generated chat API](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/ChatInfoDocumentation.lua)
- [Forever chat editor methods](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_ChatFrameBase/Shared/ChatFrameEditBox.lua)
- [Forever chat utility functions](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_ChatFrameBase/Shared/ChatFrameUtil.lua)

Settings UI references checked October 28, 2026 against the Forever branch:

- [Settings category registration and opening](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_Settings_Shared/Blizzard_Settings.lua)
- [Channel dropdown API](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_SharedXML/Mainline/UIDropDownMenu.lua)
- [Native input templates](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_SharedXML/Shared/InputBox/InputBoxTemplates.xml)
