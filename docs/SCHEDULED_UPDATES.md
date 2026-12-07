# Manual quote updates and GitHub releases

Quote additions are reviewed manually. The separate release schedule remains enabled. As of November 18, 2026, GitHub is the sole publishing
destination. CurseForge uploads and the approval-follow-up automation are retired.
Credits remain TQ Maintainers; GitHub account ownership is publicly visible.

## Quote collection retired

The daily quote-collection workflow was removed on December 6, 2026. Quotes are
added and reviewed manually using `TrumpQuotesForever/UPDATE_GUIDE.md`. The
collector and source-parser scripts remain as development utilities and historical
coverage documentation; they are not invoked by any scheduled workflow.

## Five-day GitHub publication

`Publish five-day releases` checks daily at 15:43 UTC and publishes changed content
after at least 120 hours since the latest stable release. GitHub schedules can be
delayed. No changes means no empty release; a pending draft blocks new releases.

A version-only `automation/release-vX.Y.Z` branch records the patch bump and
matching generated labels. Main stays on its development version. The workflow
runs Python/Lua/LuaJIT tests and packages an install ZIP, SHA-256 checksum and
Forever `release.json`. It creates a GitHub draft, downloads and verifies its
actual assets, checks the archive layout/version/interface/privacy and metadata,
then publishes it. Existing tags and assets are never overwritten. A failed
verification leaves the draft for inspection rather than publishing bad assets.

`Publish WoW Forever addon` is the optional explicit manual release path; its
version input must match main's TOC and must use an unused tag. Both workflows use
GitHub's short-lived workflow token. No external publishing token, paid AI API or
running desktop is required. There is no CurseForge upload or in-game updater.
Users download the install ZIP from GitHub Releases or a compatible addon manager.

Workflow permissions default to read-only, with write permissions limited to
release jobs. Untrusted PR validation has no write token or
publication access. No `pull_request_target` execution is used.
