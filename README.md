# waha-api

Installs the **waha-api** agent skill into any project: `SKILL.md`,
the `references/` docs, `scripts/` helpers, and any bundled `assets/`.

Interagisce con l'API HTTP di WAHA (WhatsApp HTTP API) su http://100.126.212.169:30010 per inviare messaggi WhatsApp, leggere chat e messaggi, gestire contatti, gruppi, sessioni, presenza, etichette e webhook. Usa questa skill quando l'utente chiede di mandare un messaggio WhatsApp, leggere o cercare chat e messaggi WhatsApp, controllare lo stato di una sessione o ottenere il QR di pairing, configurare webhook o chiamare endpoint /api/... del server WAHA, anche se non nomina esplicitamente WAHA.

## Install (recommended)

This repo follows the [Agent Skills specification](https://agentskills.io),
so it installs with a single command via [`npx skills`](https://github.com/vercel-labs/skills)
— no cloning, no config:

```bash
npx skills add https://github.com/One4Shell/waha-api-skill --skill waha-api
```

`npx skills` auto-detects which coding agents you have installed and copies
(or symlinks) the skill into the right directory for each — `.agents/skills/`
for OpenCode/Codex/Cursor/Amp, `.claude/skills/` for Claude Code, and so on.
Add `-a <agent>` to target a specific one, or `-g` to install globally
instead of per-project.

## Install (no npm required)

If you'd rather not depend on the `skills` CLI, use the plain shell
installer bundled in this repo instead:

```bash
curl -fsSL https://raw.githubusercontent.com/One4Shell/waha-api-skill/main/install.sh | bash
```

To pass options through the pipe, use `bash -s --`:

```bash
curl -fsSL https://raw.githubusercontent.com/One4Shell/waha-api-skill/main/install.sh | bash -s -- --claude
```

Or clone and run it locally (no network access needed at install time):

```bash
git clone https://github.com/One4Shell/waha-api-skill.git
cd waha-api
./install.sh --dir /path/to/your/project
```

### `install.sh` options

```
--dir <path>     Project root to install into (default: current directory)
--path <path>    Custom install path, relative to --dir
                  (default: .agents/skills/waha-api)
--claude         Shorthand for --path .claude/skills/waha-api
--force          Overwrite existing files (default: skip files that already exist)
-h, --help       Show help
```

Env vars (only used in the `curl | bash` case, i.e. no local checkout):

```
WAHA_API_REPO     GitHub "owner/repo" to fetch from (default: baked into install.sh)
WAHA_API_BRANCH   Branch/ref to fetch (default: main)
```

Either method never overwrites existing files unless `--force` is passed, so
it's safe to re-run.

## What gets installed

```
skills/waha-api/            # repo layout — also discoverable as .agents/skills/waha-api
├── SKILL.md                      # entry point the agent reads
├── scripts/                      # executable helpers, if any
├── references/                   # docs loaded into context as needed
└── assets/                       # files used in output, if any
```

## After installing

Point your agent at a project containing the skill and describe what you
need — it will pick up `SKILL.md` and follow its instructions from there.

## License

MIT
