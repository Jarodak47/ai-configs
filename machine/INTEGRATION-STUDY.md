# Étude d'intégration machine-wide — Codex & Claude

Objet : déterminer *dans quelle mesure* le workflow Unified Process AI peut être intégré
dans les fichiers de configuration Codex et Claude pour couvrir **tous les utilisateurs**
d'une machine, sans casser la configuration existante.
Aucune modification n'est faite aux fichiers home avant validation. Cette étude est une
livraison (Phase 02/03 du process) ; elle documente les choix et leur traçabilité.

## 1. Capacités réelles des deux outils (source : documentation officielle)

### Claude Code
- **Managed policy natif par OS** (chargé pour chaque session, **inexcluable** par les users) :
  - Windows : `C:\Program Files\ClaudeCode\CLAUDE.md`
  - macOS : `/Library/Application Support/ClaudeCode/CLAUDE.md`
  - Linux/WSL : `/etc/claude-code/CLAUDE.md`
- Import statique `@path` (relatif ou absolu) supporté dans un fichier global.
- **Conclusion : la couche machine-wide est native et déjà déployée** pour Claude via le
  managed policy (`C:\Program Files\ClaudeCode\CLAUDE.md` → importe
  `@C:/ProgramData/opencode/AGENTS.md`). Rien d'autre à faire côté Claude.

### Codex
- **Aucun chemin machine-wide natif, sur aucun OS** : scope global = `CODEX_HOME`
  (défaut `~/.codex`), qui lit `AGENTS.override.md` puis `AGENTS.md`. Issue upstream
  (#3853 : `/etc/codex/AGENTS`) ouverte, non résolue — pas d'équivalent Windows non plus.
- **Pas d'import `@`** : Codex charge le contenu du fichier dans le prompt, il ne peut pas
  "pointer" vers un autre fichier de façon garantie.
- `CODEX_HOME` machine-wide (pointé vers `C:\ProgramData\codex`) : rejeté — déplacerait
  auth/sqlite/sandbox/memories sous ProgramData, incompatible avec multi-user et ACL.
- **Conclusion : machine-wide natif impossible sans perte. La seule voie est le provisioning
  par utilisateur** : `~/.codex/AGENTS.md` **content-inline**.

## 2. Piège identifié : fichier "pointeur" pour Codex

État restauré actuel : `~/.codex/AGENTS.md` est un **pointeur** (11 lignes, ~1 Ko) qui dit au
modèle "lis `~/AGENTS.md`". Faille : Codex charge le pointeur dans le prompt ; la méthodologie
n'arrive que si le modèle **obéit** à l'ordre de lecture (runtime read non garanti).

**Décision** : intégration Codex = **fichier fusionné** dans `~/.codex/AGENTS.md` :
en-tête (instructions Codex, description du workflow, skill, `.env`) + ligne séparateur +
**méthodologie complète inline** (~24 Ko < limite `project_doc_max_bytes` 32 Ko par défaut).
Le contenu est toujours dans le prompt, aucun follow-through requis.

## 3. Bug d'encodage découvert (PowerShell 5.1) — cause racine de la régression

`provision-user.ps1` et `deploy-managed-policy.sh` contiennent des accents **dans des
here-strings**. Windows : une ligne `deploy-managed-policy.sh` lue par PowerShell 5.1
sans BOM est parsée en **ANSI cp1252**, mais le write-out émet de l'**UTF-8** → double-
encodage (`é` devient `Ã©`, octets `C3 83 C2 A9`).

**Décision** : tout le contenu accentué est **externalisé dans `machine/templates/*.md`
en UTF-8** (fichiers de données, pas de parsing PS). Les scripts `.ps1`/`.sh` restent
ASCII-pure pour la logique. `C:\Program Files\ClaudeCode\CLAUDE.md` déjà déployé vérifié :
octets UTF-8 corrects (`4D C3 A9`), pas de double-encodage.

## 4. Cible de provisioning (écrite par `provision-user.*`)

| Fichier | Contenu | Référence |
|---|---|---|
| `~/.codex/AGENTS.md` | `templates/codex-entry.md` + `---` + méthodologie inline | partagé `ProgramData` |
| `~/.claude/CLAUDE.md` | `templates/claude-entry.md` (import `@shared`) | partagé `ProgramData` |
| `~/.agents/skills/unified-process/` | copie du skill | partagé `ProgramData` |

Le modèle fusionné Codex = **déterministe** : pas de behavior dépendant d'un runtime read.
Le modèle Claude conserve l'import statique (mécanisme natif — pas d'inlining, le fichier
partagé est déjà la source unique à jour).

## 5. Limitations assumées (à valider)

1. **Codex reste par-utilisateur** : pas de machine-wide natif ; le provisioning est fait
   par script (idempotent). Un nouvel user doit lancer `provision-user.ps1` (ou `.sh`).
2. **Claude Code non installé sur la machine** : le managed policy est du future-proofing
   documenté ; appliqué automatiquement dès l'installation.
3. **Pas de CLI codex/claude disponible** ici pour la vérification d'exécution réelle —
   vérif manuelle à faire côté utilisateur (prompts ci-dessous).
4. La méthodologie peut grossir : si `project_doc_max_bytes` (32 Ko) est atteint, le porter
   à 64 Ko dans `~/.codex/config.toml`.

## 6. Vérification (prompts utilisateur)

- **Claude** : `/context` → "Memory files" doit lister le managed CLAUDE.md + `~/.claude/CLAUDE.md` ; puis « quel workflow suis-tu ? ».
- **Codex** : `codex exec "List active instruction sources"` → `~/.codex/AGENTS.md` en premier ; puis « quel workflow suis-tu ? ».
- **Skills** : `/skills` (Claude), `codex exec "list available skills"` (Codex) → `unified-process` présent.

## 7. Traçabilité / décisions

| # | Décision | Rationale | Fichiers |
|---|---|---|---|
| 1 | Managed policy Claude | natif, inexcluable | `deploy-managed-policy.*` |
| 2 | Codex = fichier fusionné inline | déterministe, < 32 Ko | `templates/codex-entry.md` + scripts |
| 3 | Contenu accentué externalisé UTF-8 | corrige double-encodage PS 5.1 | `templates/claude-entry.md`, `templates/codex-entry.md` |
| 4 | `CODEX_HOME` rejeté | casserait auth/sandbox multi-user | — |
| 5 | `model_instructions_file`/`experimental_instructions_file` rejeté | « remplace » au lieu d'ajouter | — |