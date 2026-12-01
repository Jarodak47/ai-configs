# Déploiement machine-wide des instructions AI

Objectif : rendre la méthodologie (AGENTS.md) lisible par **tous** les utilisateurs d'une machine,
pas seulement le compte qui a configuré. Source de vérité = repo racine (`AGENTS.md`, `codex/skills/unified-process`).

## Choix de conception

- **Claude Code** expose un managed policy natif par OS (chargé pour chaque session, **inexcluable** par les utilisateurs). → deployment machine-wide natif.
- **Codex n'a AUCUN chemin machine-wide natif** sur aucun OS (global scope = `CODEX_HOME`, défaut `~/.codex` ; issue upstream non résolue). → on ne peut pas faire machine-wide sans perte : **provisioning par utilisateur** avec **fichier fusionné** (en-tête + méthodologie inline — Codex n'a pas d'import `@`). Voir `INTEGRATION-STUDY.md` pour l'analyse complète.
- La source partagée (AGENTS.md + skill) vit dans un dossier **lisible par tous**, et chaque outil pointe vers elle (import Claude, copie Codex).

## Chemins par OS

| OS | Source partagée | Managed policy Claude | Codex (global scope) |
|---|---|---|---|
| Windows | `C:\ProgramData\opencode\` | `C:\Program Files\ClaudeCode\CLAUDE.md` | `~\.codex\AGENTS.md` (par user) |
| Linux | `/etc/opencode/` | `/etc/claude-code/CLAUDE.md` | `~/.codex/AGENTS.md` (par user) |
| macOS | `/usr/local/share/opencode/` | `/Library/Application Support/ClaudeCode/CLAUDE.md` | `~/.codex/AGENTS.md` (par user) |

## Déploiement

### Windows (PowerShell, administrateur UAC requis pour le managed policy)

```powershell
# 1. Source partagée + skill (aucun admin requis : ProgramData est inscriptible)
#    déjà effectué manuellement sur cette machine — le fichier partagé est synchronisé depuis le repo.

# 2. Managed policy — UN PROMPT UAC S'AFFICHE, cliquer « Oui »
#    (script à exécuter depuis un hôte avec droits admin, cf. ci-dessous)

# 3. Provisioning par utilisateur
powershell -File machine\provision-user.ps1 [-UserName <compte>]
```

> Le fichier de managed policy Windows est écrit via une élévation UAC (voir `deploy-managed-policy.ps1`,
> fichier de travail temporaire). Le compte `Tech-store` n'est pas admin : l'écriture dans
> `C:\Program Files` échoue sans UAC. Claude Code n'étant pas encore installé sur la machine,
> ce fichier = **future-proofing** (la doc fixe ce chemin ; le managed policy s'appliquera dès l'installation).

### Linux / macOS (bash, root requis pour les chemins système)

```bash
# 1. Déploiement machine-wide (source partagée + managed policy Claude)
sudo ./machine/deploy-managed-policy.sh

# 2. Provisioning par utilisateur (nouveau compte au premier login, ou administrateur)
sudo ./machine/provision-user.sh tech-store   # ou ./machine/provision-user.sh (user courant)
```

- `deploy-managed-policy.sh` : détecte l'OS, crée la source partagée et le managed policy Claude.
- `provision-user.sh` : idempotent ; ne modifie que ce qui diffère ; construit le **fichier fusionné** `~/.codex/AGENTS.md`
  (en-tête + méthodologie inline), l'import `~/.claude/CLAUDE.md`, copie le skill `unified-process` vers `~/.agents/skills/`.
- Contenu accentué externalisé dans `templates/*.md` (UTF-8) ; les scripts restent ASCII-pure
  (évite le double-encodage PowerShell 5.1, cf. `INTEGRATION-STUDY.md`).

## Vérification

- **Claude Code** : `/context` doit lister le managed CLAUDE.md (et `~/.claude/CLAUDE.md`) sous *Memory files* → puis « quel workflow suis-tu ? ».
- **Codex** : `codex exec "List active instruction sources"` → le global `~/.codex/AGENTS.md` doit apparaître en premier.

## Règles de non-régression

- Les scripts sont **idempotents** (comparaison de hash/contenu avant écriture ; `cmp`/`Get-FileHash`).
- Le déploiement Windows déjà en place (`C:\ProgramData\opencode\`) n'est pas modifié par les scripts Linux.
- Aucun `.env`, secret ou identifiant n'est déposé : la méthodologie est du texte public de repo.