# AI Configs

Centralized AI tool configurations for all machines.

## Structure

| Tool | Path | Install |
|------|------|---------|
| AGENTS.md | `AGENTS.md` | `cp AGENTS.md ~/AGENTS.md` |
| opencode | `opencode/` | `cp -r opencode/* ~/.config/opencode/` |
| codex | `codex/` | `cp -r codex/* ~/.codex/` |
| cursor | `cursor/` | `cp -r cursor/* ~/.cursor/` |
| claude | `claude/` | Claude reads `~/AGENTS.md` directly |
| copilot | `copilot/` | `cp -r copilot/* ~/.copilot/` |

## Quick Setup

```bash
git clone https://github.com/Jarodak47/ai-configs.git ~/ai-configs

# global methodology
cp ~/ai-configs/AGENTS.md ~/AGENTS.md

# opencode
mkdir -p ~/.config/opencode
cp -r ~/ai-configs/opencode/* ~/.config/opencode/

# codex
mkdir -p ~/.codex
cp -r ~/ai-configs/codex/* ~/.codex/

# cursor
mkdir -p ~/.cursor
cp -r ~/ai-configs/cursor/* ~/.cursor/

# copilot
mkdir -p ~/.copilot
cp -r ~/ai-configs/copilot/* ~/.copilot/
```

## Mac recovery

Use this when setting up or restoring the workflow on macOS.

### Prerequisites

- `git`
- The AI tools you use (OpenCode, Codex, Cursor, Copilot, Claude Code) installed
- For provisioning scripts: `bash` (macOS default) and appropriate permissions

### Install (default: copy)

```bash
git clone https://github.com/Jarodak47/ai-configs.git ~/ai-configs
# or: cd ~/ai-configs && git pull

cp ~/ai-configs/AGENTS.md ~/AGENTS.md

mkdir -p ~/.config/opencode ~/.codex ~/.cursor ~/.copilot ~/.claude
cp -r ~/ai-configs/opencode/* ~/.config/opencode/
cp -r ~/ai-configs/codex/* ~/.codex/
cp -r ~/ai-configs/cursor/* ~/.cursor/
cp -r ~/ai-configs/copilot/* ~/.copilot/

# Claude Code entry point (imports global AGENTS.md)
cat > ~/.claude/CLAUDE.md << 'EOF'
# Méthode globale

@~/AGENTS.md

Suis Unified Process AI (modes Rapide / Standard / Rigoureux, phases 01-04, gates, traçabilité).
Quand on te demande quel workflow tu suis, décris-le depuis AGENTS.md ci-dessus.
Applique-le sans le réciter : annonce juste le mode et la phase en une ligne au début de chaque tâche.
EOF
```

### Optional: auto-update for global methodology

If you want `git pull` to update `AGENTS.md` immediately, symlink only the global file:

```bash
ln -sfn ~/ai-configs/AGENTS.md ~/AGENTS.md
```

Keep tool config directories as copies unless you intentionally want live repo-backed config. Tool homes may contain local runtime/state.

### Verify

```bash
git -C ~/ai-configs status -sb
test -f ~/AGENTS.md && echo AGENTS_OK
test -f ~/.claude/CLAUDE.md && echo CLAUDE_OK
test -f ~/.config/opencode/opencode.jsonc && echo OPENCODE_OK
```

### Do not sync

Do not version or copy back machine-local/runtime state: sessions, caches, plugins, backups, `node_modules/`, logs, auth tokens, or `.env` files. Keep secrets in environment variables or local secret stores only.
