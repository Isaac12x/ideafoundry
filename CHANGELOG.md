# Changelog

All notable changes to Idea Foundry will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- The JavaScript dependency update retains Excalidraw 0.18.1 alongside PDF.js 6.5.438.

- The Rails app now launches its local worker from `agent_runtime/`. See [local agent setup](docs/local-agent-runtime.md) for the Python environment and inference settings.
- SQLCipher migration verifies an encrypted replacement before swapping the database file and no longer creates a plaintext backup. Migration and rekeying check for open database handles. Test databases now live under `tmp/`.
- Markdown diagrams keep their source available to copy, and tab switches preserve Turbo history.
- The project is now MIT licensed: `LICENSE` added and the README license section corrected.
- Local session handoff notes are ignored in every directory and filename casing.
- Retrying a note import from the same preview skips notes already imported by that user and adds any newly selected notes.
- The knowledge-base tree uses a set to match hidden sidecar paths, speeding up folder scans with many annotated media files.
- Workspace backups include attachment metadata for ideas with files. A failed tar command marks the backup as failed. Automatic cleanup waits for a completed backup and preserves manual exports.

- Opening a new idea keeps drafts in other tabs available for autosave. Daily cleanup preserves captured work and removes only old, untouched empty drafts.
- The ideas list and inbox check for resumable drafts in batches. The ideas list skips loading structured entries when their tabs are disabled.
- When the transcription queue rejects a job, the file becomes available for retry immediately. The Transcribe action reports the queue failure, and the background sweep can try again.

- Infra reorganized under `infra/`: `Brewfile`, `Dockerfile`, `docker-compose.yml`, `Caddyfile*` and the launchd plist moved there; sidecars now live in `infra/services/{ocr,long_ocr,voice_id}` (was `ocr_service/`, `long_ocr_service/`, `services/voice_id/`). Run compose with `docker compose -f infra/docker-compose.yml ...`, `brew bundle --file=infra/Brewfile`, build the app image with `docker build -f infra/Dockerfile .`. Compose project name is pinned to `idea-app`, so containers and volumes keep their names. Map in `infra/README.md`.

### Added

- API-created intake Submissions notify the user and link directly to the new Submission; appends stay quiet and duplicate source references return 409.

- Repository security policy and private vulnerability reporting guidance, plus weekly Dependabot update configuration for maintained dependency manifests.
- Render marked standalone HTML artifacts with inline JavaScript in an opaque sandbox, including nested source previews. Deny app-origin access, remote connections and form submissions; keep ordinary HTML script-free and annotatable.

- Knowledge base transcript: karaoke view. The current line stays centered (smooth, none under reduced motion, paused briefly while you scroll) and its words fill with the accent in step with playback; finished lines go back to grey. Text stays selectable.
- Ask Agent sidebar: Expand and Ask AI always land in the right-hand bar (also when the agent is not running, which it says). Sending a question and the agent's answer update live, no reload; answers keep their line breaks. The sidebar polls every 3s only while an answer is pending and the tab is visible, and polling never counts as typing-lock activity.
- Markdown: `->`, `<-`, `<->` and `=>` render as real arrows, and fenced `mermaid` blocks render as diagrams (local, sandboxed).
- Knowledge base build plans: a project kind for "I want to build X and need to know these methods", with a methods checklist instead of research tests.
- Knowledge base media notes: a "Why I saved this" note per file, stored in a hidden `<file>.note.md` sidecar so the media and its note show as one item (note field in the download form, tree marker with the note's first line as tooltip, brief "Saved" state, notes are searchable from the idea-link picker).
- Knowledge base viewers: rotate/zoom 3D models (STL, OBJ, glTF/GLB, PLY, STEP/IGES/BREP; `.f3d`/`.sldprt`/`.blend` show an export hint plus any embedded preview), zip/7z/rar/tar archive trees, comics (`.cbz`/`.cbr`/`.cb7`/`.cbt`) and ebooks (`.epub` natively; `.mobi`, `.azw3`, `.fb2`, … via Calibre `ebook-convert`, `.djvu` via `ddjvu`; missing tools show a notice). Animated GIFs get a pause/play toggle (Space or click) and start paused under `prefers-reduced-motion`. One shared control bar and notice style across book, comic and 3D viewers.
- Knowledge base bookmarks: right-hand panel with the document's contents and your saved places for PDFs, ebooks and comics (`B` adds one, named after the current chapter or page, with page or % shown, inline 5s Undo on delete).
- Scoring: a Cost scorecard (cost to test / make / sell, lower is better and inverted into points) and user-defined scorecards with weights, scales and work thresholds (Settings > Scoring). The idea form labels the weighted score and each scorecard, and hints at enabling scorecards the template leaves off.
- Knowledge base: password-lockable projects (the whole project, including media history, becomes one AES-256 7z archive with encrypted names; locking and unlocking run in the background with a visible working state).
- Knowledge base downloads: a start/end time in a video link (including `t=`/`start=`/`end=` and links wrapped inside another URL such as a suspended-tab page) downloads only that clip; the download prompt shows it as a chip.
- Knowledge base media: cut parts out of video and audio (`I`/`O` mark a cut, applied on save), screenshot a video frame (`S`) and attach it to an idea, selectable text in images (local OCR overlay, Text panel, Copy), time-coded selectable transcripts with captions, and image edits that show immediately after saving.
- Knowledge base structure: drag to re-arrange and persist order, sort by name, type, date, added or size (ascending/descending, per folder override), "also in" aliases for one file in several folders (Alt-drag or context menu; `Alt`+`Up`/`Down` reorders), and bidirectional Related links in the file header.
- Knowledge base web pages: Wikipedia pages keep Wikipedia's look in the saved PDF, reader-mode PDFs are cleaner, and references can be pulled later from the file header.
- Ideas: themes (tokenized picker on the idea form, Settings > Themes to rename/recolor/delete) and a "Group ideas by theme" view in list and grid; create a topology inline from the idea form; link KB projects, folders and files to an idea at creation and on edit.
- Shared toast, keyboard-hint and entrance-motion styles for the new knowledge base and idea surfaces (`prefers-reduced-motion` respected).
- Local agent distills YouTube transcripts into hidden, searchable fact digests (`MediaDigest`, tools `write_media_digest` / `search_media_digests`; work derived from DB state so it survives agent downtime). First iteration uses captions only (YouTube and other sites; videos without English captions or direct video files wait as `awaiting_audio`); audio STT + frame vision (`av_v1`) will supersede it.
- Knowledge-base web page downloads (Wikipedia, Grokipedia, …) with citations pop a reference picker dialog as soon as the page is saved; picking any moves the page into its own `{title}/` folder with the sources in `{title}/{title}-references/`.
- Knowledge-base **Basics** tab with an interactive periodic table: series/trend heatmaps, live temperature state-of-matter, discovery timeline with discoverers, electron shells/orbitals/valence, isotopes, oxidation states, nuclear-relevance notes, wide/compact layouts, keyboard navigation, and a print-ready reference sheet.
- Periodic table expanded into a reference and design bench: 40 measurable properties (radii, electronegativity scales, full ionisation series, thermal, mechanical, electrical, abundance, supply risk, price) with plain-language trend notes; classification lenses for orbital blocks, metallicity, crystal structure, magnetism, Goldschmidt class, biological role and discovery method; a tile-anatomy legend; an 8-tab element dossier (term symbols, Shannon ionic radii, isotopes with exact masses and decay modes, predicted and catalogued compounds, geolocated discovery story, producers/reserves/recycling); and a selection tray feeding nine instruments — compound builder with charge balancing and IUPAC names, formula/molar-mass/solution calculator, exact equation balancer with limiting-reagent stoichiometry, alloy designer (wt%↔at%, VEC, δ, ΔSmix, Hume-Rothery), side-by-side comparison, periodicity and property scatter plots, a 3,383-nuclide Segrè chart with binding-energy curve, a world discovery map, and a guide/glossary.

- Project-site and README development timelines that distinguish the working product from the longer-term platform direction, plus a macOS LaunchControl companion recommendation for easier LaunchAgent monitoring and recovery.
- Edit-button-gated knowledge-base studios for images, video, audio, PDFs, HTML, and opaque media, with canvas/timeline/waveform/page tools, asynchronous local rendering, atomic saves, and checksum-addressed revision history.
- Knowledge-base drag-and-drop copies external files into the selected local folder, with collision-safe filenames and immediate Turbo tree updates.
- Per-source and per-folder emoji/image icons, a global folder-icon default in Display settings, and favourites for knowledge-base files and folders.
- Knowledge-base filesystem AI jobs from the context menu, including typed or FluidVoice-transcribed requests and Markdown results or errors in a local `job_results/` folder.
- A separated “Open in Finder” action at the bottom of the knowledge-base context menu.
- Knowledge-base folder actions for collapsing or uncollapsing every nested folder in a source.
- Knowledge-base file headers with full extensions, created/modified dates, and selectable, copyable image and video previews.
- Multiple scoring systems, including a founder scorecard with seven 1-5 criteria and a 24/35 gate for active work and Kanban placement.
- Right-click idea cards can add ideas to Kanban board columns or named lists.
- Backlog items can include multiple uploaded images with inline thumbnails.
- Static GitHub Pages project overview site and deployment workflow.
- Configurable page quote shown below the navigation bar.
- Backlog markdown checklist subitems with per-item toggles and remaining/total counts.
- Named lists alongside Kanban columns, including a Lists default-view setting.
- Scoped idea document tokens for agents, LLMs, and harnesses to update an idea's working document with history-tracked API changes.
- Downloadable per-idea agent skill markdown for sharing idea document API instructions with agents.
- Local Agent settings, audit records, app-domain tools, recommendations, and supervisor hooks for the app-owned Idea Foundry worker.
- Local Agent questions on the AI Agents settings page, with queued answers linked into the audit trail and app-wide database context available through the Rails tool bridge.
- Comprehensive idea history snapshots and restore support for calculations, drawings, enrichment metadata, todos, notes, tools, competitors, media, scores, and list/topology memberships.
- Multiple Kanban boards with board-scoped columns, idea placement, and drag-and-drop moves.
- Native `docs/kb/` markdown files are automatically included in the KB.
- Topology-triggered template fields, GitHub credential settings, and GitHub repository release tracking for software ideas.
- KB Maxims section for high-importance reminders alongside IPFs/BPFs.
- Markdown responses for scoped idea document API reads via Rails 8.1's native markdown renderer.
- Structured Rails event reporting for scoped idea document reads and updates.
- App-wide Ask Agent chat sidebar for queuing local-agent questions from any page.
- Inline local-agent recommendation hints on idea pages with full diff previews and collapsed addition/file review.
- Intake batch imports for Apple Notes, Notion, Google Keep, and Evernote exports with selectable folders before import.
- OS keychain-backed recovery passphrase storage with an external file fallback and legacy storage migration.
- Rack::Attack throttling for recovery secret and local upgrade endpoints.
- Active Storage upgrade migrations and idea TLDR persistence.
- Static 400 and unsupported-browser error pages with app icons.
- Mobile Uplink security setting with install and encrypted pairing QR codes.
- File storage backup contract documenting local durable storage beside the app.
- Default page quote fallbacks and additional typing-lock unlock prompts inspired by Ford, Feynman, and Create or Perish.
- LaunchAgent startup now brings up the Docker/Podman Compose sidecar services before Rails.

### Changed

- Refined the project-site narrative around capture, provenance, and the working product, and made the hero film return to its still artwork after playing once.
- URL-based knowledge-base file creation now queues downloads without reloading the page and refreshes the exact destination folder when the asynchronous job finishes.
- The keyboard-shortcuts helper now appears as `/shortcuts/` at the bottom-right edge of the notes bar.
- Batch imports now discover local Apple Notes databases directly, preview folders and individual notes, and route cloud note apps through OAuth-oriented connection flows.
- Local attachment OCR now uses Surya with block HTML metadata while preserving complete extracted text for saving.
- Idea creation no longer asks for Kanban board or named-list placement; placement remains available after the idea exists.
- Updated the app to resolve Rails 8.1.3 and Puma 8, with Rails 8.1 local CI and framework-default upgrade prep.
- Adopted Rails 8.1 framework defaults and regenerated schema dumps with Rails 8.1 alphabetized column ordering.
- Inbound email now enters the submission intake queue by default, while explicit `[IDEA-id]` subjects still update existing ideas directly.
- Kanban idea cards no longer show tools or competitor summaries.
- Idea work tokens are now gated by a settings toggle and the idea page shows only one compact token control.
- Backlog is now disabled by default and requires `BACKLOG_ENABLED=true` when building or running the app.
- AI agent settings now live at `/settings/ai-agents` and no longer expose model or inference URL overrides.
- Ask Agent moved out of `/settings/ai-agents` into a bottom-right resizable overlay.
- On/off settings toggles now autosave without requiring an extra settings form submission.
- SQLCipher recovery keys can rekey to stronger scrypt defaults and plaintext migration backups are removed after encryption.
- Setup, development, production, and CI configuration now target the Rails 8.1 and SQLCipher app runtime.
- Manual and scheduled backups now treat every user-owned Active Storage blob as first-class data.
- Settings pages now group related sections, combine display and idea-tab controls, and present scoring systems in dedicated panels.

### Fixed

- The new-idea page's right-hand scoring sidebar scrolls on its own instead of only once the page reaches the bottom.
- Knowledge base reference picker no longer re-opens over an unrelated page: it only opens by itself on the saved page's own file, and otherwise arrives as a non-blocking "Pick references" toast.
- Idea form topology picker no longer auto-checks parents and siblings or stacks highlight boxes, and uses accent-coloured controls.
- Sort, Related and Attach-to-idea popovers close on `Escape` and (sort, related) outside click, returning focus; popover text meets 4.5:1 contrast.
- Periodic table data: standard atomic weights (Li 6.94, not 7), corrected discovery history (e.g. fluorine — Moissan 1886; aluminium — Ørsted 1825; promethium — Marinsky, Glendenin & Coryell; radon — Halle), unbound-resonance widths no longer shown as half-lives, and full-precision isotope abundances.
- The backlog side-door on the lock screen now works in the packaged app: it was gated on `!Rails.env.production?` while `bin/start` defaults to production, so it never appeared. `BACKLOG_ENABLED` is the only gate now.
- The lock, fingerprint-setup, authenticator, and score screens fit one screenful with scrolling disabled, and no longer repeat the wordmark above the heading.
- Typing-challenge metrics update in real time: the clock ticks between keystrokes, and accuracy counts every character committed, so a corrected typo still costs.

- Solid Queue pollers no longer crash-loop with "database is locked": SQLite databases now wait for write locks with Rails' GVL-releasing busy handler (`timeout`) instead of the `busy_timeout` pragma, which blocked every other thread in the process while it waited.
- Concurrent `bin/dev` instances now scan from the preferred Rails port and use the next free TCP port instead of failing on port 3000 conflicts.
- Fresh installations now start with no Kanban boards, lists, or ideas, and empty Ideas/Planning page visits no longer create a board.
- Removed the globally mounted Activity drawer that exposed unstyled Activity, close, and reload controls above the notes bar.
- Fresh production installations now prepare missing or empty databases without asking for a nonexistent recovery passphrase, and recovery screens no longer mount workspace-only activity/dialog controls.
- Named installations now keep their LaunchAgents, logs, Docker/Podman Compose resources, host ports, and local HTTPS proxies separate, while preserving `idea-app` and its legacy ports as the default.
- Fresh installs pass their generated secret key into production database preparation and asset compilation, and defer database preparation when encrypted data still needs its recovery passphrase.
- Installer reruns no longer reinstall Bundler or prompt to overwrite its executables when `bundle` is already available.
- macOS installs now reject Desktop, Documents, and Downloads checkouts before registering an unreadable LaunchAgent, with guidance to use an application directory.
- Installer port overrides are validated, and LaunchAgent files are not written until database and asset setup succeeds.
- Browser-native prompts, alerts, and confirmations now use a shared Idea Foundry dialog, including styled add/delete flows for notes-toolbar tabs and consistent destructive treatment across Turbo actions.
- Knowledge-base reloads reopen the last valid document instead of resetting to the first available file.
- Local HTTPS access through `ideas.local:8443` is allowed by Rails host authorization.
- Batch import export uploads are available again for note apps without OAuth support, and individual note selections no longer override folder selections.
- Ask Agent now only renders while the local agent is enabled and live, and its launcher icon changes at most once per day.
- Local agent harness probes to `/local-agent/tools` now receive JSON tool discovery instead of falling through to the app catch-all.
- Resend inbound email setup now uses the mounted `/rails/action_mailbox/resend/inbound_emails` webhook route.
- Backlog edit, delete, and completion streams now preserve item context and refresh counts/empty states.
- KB now fills the viewport below the app header and IPFs/BPFs content is centered within its panel
- Typing lock failed attempts now persist the real score in the database, hide the retry box during cooldown, and keep prompt words intact when wrapping.
- Unsaved edits on existing ideas are now encrypted locally and can be restored after the app locks.
- Idea index and topology cards once again expose enabled structured-entry quick add summaries.
- Multi-file media uploads from the idea edit page now create one history entry per upload batch instead of one per file.
- Missing saved KB folders remain listed as unavailable so the path can be updated.
- Idea media controls now keep Ask Agent out of navigation, show extracted attachment parts in the form sidebar, and separate image thumbnails from document attachments.
- Development now uses its own Solid Queue database so encrypted production queue data does not break local page loads.
- User settings are normalized after security-settings encryption so local security lock checks do not crash on double-encoded settings.
- Idea image editor uploads now center the editing modal in the viewport and keep actions visible while page scrolling is locked.

### Security

- Remediated the open GitHub dependency alerts by pinning patched DOMPurify, Immutable, lodash-es, Nano ID, and Pillow releases across npm, Yarn, and the local OCR image.
- Consolidated all 12 open Dependabot updates: Kaminari 1.3.3; Python service dependencies; and GitHub Pages actions checkout 7, configure-pages 6, and deploy-pages 5. Patched Yarn resolutions to @xmldom/xmldom 0.8.15, DOMPurify 3.4.17, and Nano ID 5.1.16, then rebuilt the affected book and Mermaid bundles.
- Updated OCR to Surya 0.24.0 and Pillow 13.0.0, removed the obsolete Pillow override, and moved the OCR and voice ID images to Python 3.14 because onnxruntime has no CPython 3.15 wheel; updated the voice ID model download call for Hugging Face Hub 2.4.0.
- Knowledge-base media edits validate configured source paths, reject symlink/traversal access, invoke local tools without a shell, preserve original bytes, and record before/after checksums plus edit recipes in the human activity trail.
- Persisted recovery passphrases are moved out of app-local storage into platform secure storage when available.
- SQLCipher and recovery-secret configuration values are filtered from logs.

## [1.4.0] - 2026-05-12

### Added

- Typing fingerprint lock with inactivity timeout, manual locking, and optional authenticator app verification
- Idea index list view toggle with compact score rows
- Configurable idea detail tabs, including structured tool and competitor entries
- Idea-attached Excalidraw drawings with hero and attachment roles
- Auto-draft idea creation with orphaned draft cleanup
- Archived ideas view with restore support and idea search
- Web enrichment workflow for idea competitors, market context, and resources
- `.btn-xs` size variant for extra-small inline action buttons

### Changed

- Typing fingerprint enrollment and unlock now submit automatically after a complete matching sample is captured
- Standardized button sizes across the app for visual consistency
- Scheduled backup notifications now use the configured backup recipient and enqueue email delivery
- Recurring digest jobs now accept scheduler positional arguments

### Fixed

- Typing lock timeout now counts from the last recorded activity instead of the original unlock time
- Typing lock failures now show a decoy score response while successful unlocks transition through a top-of-page Three.js lock animation
- Typing lock unlock submissions now bypass Turbo so successful matches can render the transition and continue to the requested page
- Drag-scrolled tab rows now reset cleanly when the window loses focus
- Scoring system now always produces scores in 0.0–10.0 range instead of -1.0–9.0
- Idea search filters now use SQLite-compatible case-insensitive matching
- KB and IPFs/BPFs tabs now share the same full-height page layout

## [1.3.0] - 2026-03-28

### Added

- Threaded notes system for ideas with collapsible tree UI
- Calendar reminder UI with .ics download and Google Calendar links
- Calendar reminder design specification

## [1.2.0] - 2026-03-24

### Added

- Intake submission system with email ingestion and fuzzy matching
- API key management for external submissions
- Caddy HTTPS reverse proxy configuration
- One-line installer with templatized plist for any user

### Fixed

- SQLite locking under concurrent access
- Rack deprecation warnings

## [1.1.0] - 2026-03-16

### Added

- Todo checklist per idea
- Backlog description list rendering
- README documentation

### Fixed

- Email buttons mismatch and functionality
- Ideas restricted to a single list
- Color picker
- Image rendering
- Various UI gremlins

### Security

- Bumped nokogiri from 1.18.10 to 1.19.1
- Bumped rack from 3.2.1 to 3.2.5
- Bumped uri from 1.0.3 to 1.0.4
- Bumped esbuild from 0.20.2 to 0.25.0

## [1.0.0] - 2026-02-24

### Added

- Idea lifecycle tracking with 9 states (spark through archived)
- Weighted scoring system (TRL, Difficulty, Opportunity, Timing)
- Kanban boards with drag-and-drop list management
- 3D topology graph with idea relationships
- Version history with git-like snapshots and diffs
- Rich text editing with TipTap and image uploads
- Image editor with paint, crop, undo, and reset
- Custom templates with draggable field definitions
- Build backlog with prioritized task tracking
- Export and backup system
- Dark Forge theme with editorial typography

[unreleased]: https://github.com/Isaac12x/ideafoundry/compare/v1.4.0...HEAD
[1.4.0]: https://github.com/Isaac12x/ideafoundry/compare/v1.3.0...v1.4.0
[1.3.0]: https://github.com/Isaac12x/ideafoundry/compare/v1.2.0...v1.3.0
[1.2.0]: https://github.com/Isaac12x/ideafoundry/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/Isaac12x/ideafoundry/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/Isaac12x/ideafoundry/releases/tag/v1.0.0
