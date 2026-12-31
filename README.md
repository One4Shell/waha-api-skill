<div align="center">

![waha-api animated banner](https://capsule-render.vercel.app/api?type=waving&color=0:25D366,100:0d1117&height=150&section=header&text=waha-api&fontSize=52&fontColor=e6edf3&fontAlignY=38&desc=Agent%20skill%20for%20the%20WAHA%20WhatsApp%20HTTP%20API&descAlignY=63&descSize=16&animation=fadeIn)

<h1>waha-api</h1>

![Typing tagline: WhatsApp automation via the WAHA HTTP API, curl wrapper scripts/waha.sh, installs in one command with npx skills](https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=22&pause=1000&color=25D366&center=true&vCenter=true&width=620&lines=WhatsApp%20automation%20via%20the%20WAHA%20HTTP%20API;Curl%20wrapper%3A%20scripts%2Fwaha.sh;Installs%20in%20one%20command%20with%20npx%20skills)

[![GitHub stars](https://img.shields.io/github/stars/One4Shell/waha-api-skill?style=for-the-badge&logo=github&logoColor=white)](https://github.com/One4Shell/waha-api-skill/stargazers)
[![GitHub forks](https://img.shields.io/github/forks/One4Shell/waha-api-skill?style=for-the-badge&logo=github&logoColor=white)](https://github.com/One4Shell/waha-api-skill/forks)
[![License: MIT](https://img.shields.io/github/license/One4Shell/waha-api-skill?style=for-the-badge&logo=opensourceinitiative&logoColor=white)](LICENSE)
[![Skill version 1.0.0](https://img.shields.io/badge/skill_version-1.0.0-25D366?style=for-the-badge&logo=markdown&logoColor=white)](skills/waha-api/SKILL.md)
[![Runtime: bash + curl](https://img.shields.io/badge/runtime-bash_%2B_curl-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)](https://github.com/One4Shell/waha-api-skill#requirements)

![Tech stack icons: Bash, Markdown, Node.js, Git, GitHub](https://skillicons.dev/icons?i=bash,markdown,nodejs,git,github&theme=light)

**Quick navigation:** [Overview](#overview) · [Features](#features) · [Tech Stack](#tech-stack) · [Requirements](#requirements) · [Installation](#installation) · [Usage](#usage) · [Configuration](#configuration) · [Repository Structure](#repository-structure) · [Contributing](#contributing) · [License](#license)

</div>

## Overview

`waha-api` is an [Agent Skill](https://agentskills.io) that teaches coding agents how to drive a running **WAHA (WhatsApp HTTP API)** server over HTTP — sending WhatsApp messages and media, reading chats and messages, managing contacts, groups, sessions, presence, labels, channels and webhooks.

The repository ships the skill itself under `skills/waha-api/` together with a dependency-free installer, so it can be added to any project with a single `npx skills` command or a plain `curl | bash` one-liner.

> [!NOTE]
> The skill and its helper script default to the base URL `http://100.126.212.169:30010`. To point the skill at your own WAHA instance, export `WAHA_BASE_URL` (and `WAHA_API_KEY`) before running any command — see [Configuration](#configuration).

## Features

<table>
<tr>
<td width="50%" valign="top">

**💬 Send anything**
Text, images, files, voice notes, video, stickers (including `asNote`), locations, vCards and polls — plus reactions, stars, forwards, replies, custom link previews and read receipts.

</td>
<td width="50%" valign="top">

**🗂 Read chats and messages**
List chats, fetch chat overviews (`lastMessage`, name, picture), read message history with limits, offsets, sorting, timestamp ranges, `fromMe` and acknowledgement filters.

</td>
</tr>
<tr>
<td width="50%" valign="top">

**👥 Contacts and groups**
Number-exists checks, contact search, about/profile pictures, block and unblock; full group management: create, leave, participants add/remove/promote/demote, invite codes, join requests and group security settings.

</td>
<td width="50%" valign="top">

**🔐 Sessions and pairing**
Status-driven workflow (`WORKING`, `SCAN_QR_CODE`, `STARTING`, `STOPPED`, `FAILED`, passkey states), QR as PNG or raw string, SMS/voice pairing codes, start/stop/restart/logout and session config updates.

</td>
</tr>
<tr>
<td width="50%" valign="top">

**🪝 Webhooks and observability**
Per-session webhook configuration with retries, custom headers and HMAC, the full list of webhook events, plus server `version`, `status`, `environment` and `/health` checks for troubleshooting.

</td>
<td width="50%" valign="top">

**🧰 Self-contained curl wrapper**
`scripts/waha.sh` sets the base URL and `X-Api-Key` header, accepts inline JSON or `@file` bodies, saves binary responses (QR PNG, media) with `--out`, and exits non-zero on non-2xx replies.

</td>
</tr>
<tr>
<td width="50%" valign="top">

**🔒 Safety-aware instructions**
The skill forbids writing or echoing the API key, requires confirmation before sending to new numbers, multiple recipients or groups, and restricts server stop/restart to explicit user requests.

</td>
<td width="50%" valign="top">

**📚 Bundled reference docs**
An endpoint catalog grouped by area and a recipe book of ready-to-use JSON payloads and error-handling tables are loaded into context only when needed.

</td>
</tr>
</table>

### API coverage

| Area | What the skill covers |
|---|---|
| Sessions | List, get, create, update, delete, start, stop, restart, logout, `me`, `capping`, `timelock` |
| Pairing & auth | QR (`format=image` or `raw`), request code by SMS/voice, passkey challenge/confirm, session screenshot |
| Sending | Text, image, file, voice, video, sticker, location, contact vCard, poll, poll vote, seen, typing, reaction, star, forward, reply |
| Chats & messages | Chat list and overview, chat picture, message history and filters, single message, read, pin/unpin, edit, delete, archive, unread |
| Contacts | All contacts, detail, search, check-exists, about, profile picture, block/unblock, rename |
| Groups | CRUD, leave, refresh, join info/join, participants, admin promote/demote, picture, description, subject, invite code, security settings |
| Presence | Online/offline, typing/recording/paused per chat, subscribed presences, presence subscribe |
| Profile | Read profile, change name, status, profile picture |
| Status (stories) | Text, image, voice, video, delete, pre-generated message IDs |
| Channels (newsletters) | List, create, detail, delete, message preview, follow/unfollow, mute/unmute, search |
| Labels, LID, media | Business labels (list/create/update/assign), LID ↔ phone mapping, voice/video conversion |
| Calls & events | Reject incoming call, send calendar/event messages |
| API keys | List, create, update, delete keys, including media and control scopes |
| Observability | `/api/server/version`, `/api/server/status`, `/api/server/environment`, `/health`, `/api/server/stop` |

Full details live in [`skills/waha-api/references/endpoints.md`](skills/waha-api/references/endpoints.md) and [`skills/waha-api/references/recipes.md`](skills/waha-api/references/recipes.md).

## Tech Stack

- **Bash** — `install.sh` and `skills/waha-api/scripts/waha.sh` (`set -euo pipefail`), no runtime dependencies.
- **curl** — all HTTP traffic to WAHA; JSON bodies via `--data-binary`, binary-safe downloads via `--out`.
- **Markdown / Agent Skills format** — `SKILL.md` frontmatter (`name`, `description`, `version`, `license`, `compatibility`, `tags`) plus `references/` documents.
- **Node.js** — only required for the optional `npx skills` installation path.

## Requirements

- A reachable WAHA server and its API key (sent as the `X-Api-Key` header).
- `bash` and `curl` for the installer and the API wrapper.
- `git` only if you clone the repository instead of downloading it.
- Node.js only if you use the `npx skills` installation method.

## Installation

### Option 1 — `npx skills` (recommended)

This repo follows the [Agent Skills specification](https://agentskills.io), so it installs with a single command via [`npx skills`](https://github.com/vercel-labs/skills) — no cloning, no config:

```bash
npx skills add https://github.com/One4Shell/waha-api-skill --skill waha-api
```

`npx skills` auto-detects which coding agents you have installed and copies (or symlinks) the skill into the right directory for each — `.agents/skills/` for OpenCode/Codex/Cursor/Amp, `.claude/skills/` for Claude Code, and so on. Add `-a <agent>` to target a specific one, or `-g` to install globally instead of per-project.

### Option 2 — shell installer, no npm required

```bash
curl -fsSL https://raw.githubusercontent.com/One4Shell/waha-api-skill/main/install.sh | bash
```

To pass options through the pipe, use `bash -s --`:

```bash
curl -fsSL https://raw.githubusercontent.com/One4Shell/waha-api-skill/main/install.sh | bash -s -- --claude
```

### Option 3 — clone and run locally (no network at install time)

```bash
git clone https://github.com/One4Shell/waha-api-skill.git
cd waha-api-skill
./install.sh --dir /path/to/your/project
```

### `install.sh` options

| Option | Description |
|---|---|
| `--dir <path>` | Project root to install into (default: current directory) |
| `--path <path>` | Custom install path, relative to `--dir` (default: `.agents/skills/waha-api`) |
| `--claude` | Shorthand for `--path .claude/skills/waha-api` |
| `--force` | Overwrite existing files (default: skip files that already exist) |
| `-h`, `--help` | Show help |

### Installer environment variables

Used only by the remote (`curl | bash`) path, where there is no local checkout:

| Variable | Default | Description |
|---|---|---|
| `WAHA_API_REPO` | `One4Shell/waha-api-skill` | GitHub `owner/repo` to fetch the installer payload from |
| `WAHA_API_BRANCH` | `main` | Branch/ref to fetch |

Every installation method skips files that already exist unless `--force` is passed, so re-running the installer is safe.

### What gets installed

```
<project>/.agents/skills/waha-api/      # default path; .claude/skills/waha-api with --claude
├── SKILL.md                            # entry point the agent reads
├── references/                         # endpoint catalog and recipe book, loaded on demand
├── scripts/                            # waha.sh — curl wrapper for the WAHA HTTP API
└── assets/                             # bundled assets (currently only .gitkeep)
```

## Usage

### With a coding agent

Point your agent at a project containing the skill and describe what you need — it picks up `SKILL.md` and follows its workflow: verify the API key and connectivity, check the session status (and start or pair it if needed), call the right endpoints, then report back concisely.

### Verify connectivity and session state

```bash
export WAHA_API_KEY="<your-api-key>"
scripts/waha.sh GET /api/sessions
```

Interpretation, as documented in the skill:

| Result | Meaning / next step |
|---|---|
| `200` | Sessions list returned as JSON |
| `401` | API key missing or wrong — check `X-Api-Key` |
| `WORKING` | Session is connected and ready to send/read |
| `SCAN_QR_CODE` | Pairing required — fetch the QR and scan it from WhatsApp → Linked devices |
| `STARTING` | Wait a few seconds and re-check |
| `STOPPED` / `FAILED` | `POST /api/sessions/<session>/start`, or create the session first |
| `PASSKEY_REQUIRED` / `PASSKEY_CONFIRMATION_REQUIRED` | Passkey flow documented in `references/endpoints.md` |

### Use the helper script

```
waha.sh [--out FILE] METHOD PATH [JSON_BODY|@FILE]
```

```bash
# List sessions
scripts/waha.sh GET /api/sessions

# Send a text message
scripts/waha.sh POST /api/sendText '{"session":"default","chatId":"393331234567@c.us","text":"Hello!"}'

# Pairing QR as a raw string
scripts/waha.sh GET '/api/sessions/default/auth/qr?format=raw'

# Save the QR PNG (or any binary response) to a file
scripts/waha.sh --out /tmp/waha-qr.png GET /api/sessions/default/auth/qr

# Send a JSON body loaded from a file
scripts/waha.sh POST /api/sendText @payload.json
```

`waha.sh` prints the response body, adds the `X-Api-Key` header, and exits with a non-zero status (plus a truncated response snippet) when WAHA answers with a non-2xx code.

> [!TIP]
> Never paste the API key into files, commits or chat transcripts. The skill instructs agents to read it from `WAHA_API_KEY` (or a secret store) and to ask you for it when it is not set.

## Configuration

| Variable | Used by | Required | Default | Description |
|---|---|---|---|---|
| `WAHA_API_KEY` | `scripts/waha.sh` | Yes | — | Sent as `X-Api-Key` on every `/api/...` request |
| `WAHA_BASE_URL` | `scripts/waha.sh` | No | `http://100.126.212.169:30010` | Base URL of the WAHA server; overrides the default host |
| `WAHA_API_REPO` | `install.sh` (remote install) | No | `One4Shell/waha-api-skill` | GitHub `owner/repo` used when running the installer without a local checkout |
| `WAHA_API_BRANCH` | `install.sh` (remote install) | No | `main` | Branch/ref used when running the installer without a local checkout |

> [!NOTE]
> The WAHA dashboard (`<WAHA_BASE_URL>/dashboard/`) uses HTTP Basic Auth (`WAHA_DASHBOARD_USERNAME` / `WAHA_DASHBOARD_PASSWORD`), which is separate from the API key. Global webhooks are configured server-side through `WHATSAPP_HOOK_*` variables, while per-session webhooks are stored in the session `config.webhooks` field.

## Repository Structure

```
waha-api-skill/
├── install.sh                              # dependency-free installer (bash + curl)
├── LICENSE                                 # MIT license
└── skills/
    └── waha-api/                           # the skill (Agent Skills layout)
        ├── SKILL.md                        # workflow, auth rules, chatId conventions
        ├── references/
        │   ├── endpoints.md                # endpoint catalog grouped by area
        │   └── recipes.md                  # ready payloads, flows, webhook events, error table
        ├── scripts/
        │   └── waha.sh                     # curl wrapper for the WAHA HTTP API
        └── assets/                         # bundled assets (placeholder .gitkeep only)
```

## Contributing

Issues and pull requests are welcome in the [repository](https://github.com/One4Shell/waha-api-skill). When changing endpoint coverage, keep `references/endpoints.md` and `references/recipes.md` in sync with the WAHA version you tested against, and pass through `install.sh --force` when verifying a local reinstall.

## Notes

- The skill's own reference material, `SKILL.md` and the messages printed by `scripts/waha.sh` are currently in Italian; this README is in English.
- The default base URL points to a specific WAHA host. Always set `WAHA_BASE_URL` for your own server.
- Endpoint availability varies between WAHA versions; the skill documents checking `GET /api/server/version` when an endpoint answers `404`.
- `skills/waha-api/assets/` contains only a `.gitkeep` placeholder — no assets are bundled yet.

## License

Released under the [MIT License](LICENSE) — Copyright (c) 2026 waha-api contributors.
