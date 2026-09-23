---
description: "Initialize a new project following the AGENTS.md methodology: create docs/01-04 structure, .gitignore, AGENTS.md symlink, and the status.md loop log from the template."
agent: build
---

# Initialisation d'un nouveau projet

Prépare la structure du projet selon AGENTS.md (Project Initialization) et initialise le log du loop engineering. Aucun code de fonctionnalité n'est généré.

Projet : $ARGUMENTS

## Étapes

1. Confirme que tu es à la racine du nouveau projet (pas un dossier existant). Si `$ARGUMENTS` est vide, demande le chemin.
2. Vérifie qu'il ne s'agit pas d'un projet legacy déjà en production — si oui, applique la Legacy Projects Policy (adoption minimale, pas de refonte).
3. Exécute le script d'initialisation cross-platform (Windows/macOS/Linux) —
   ne jamais recréer le bash `mkdir -p` / `ln -s` à la main :

    ```bash
    python3 ${OPENCODE_CONFIG_DIR:-$HOME/.config/opencode}/tools/init-project/init.py --project-dir . --title "<nom>"
    ```

    Équivalent PowerShell :

    ```powershell
    python3 "$env:OPENCODE_CONFIG_DIR/tools/init-project/init.py" --project-dir . --title "<nom>"
    ```

    Le script crée `docs/01-04`, tient `.gitignore` à jour (idempotent),
    pose le lien AGENTS.md (fallback copie sous Windows) et copie les
    modèles `status.md` + `dependency-graph.json` s'ils sont absents.

4. Le script a déjà copié `templates/status.md` vers `docs/status.md` et
   `templates/dependency-graph.json` vers `docs/dependency-graph.json`
   uniquement si ces fichiers n'existent pas. Vérifie qu'ils existent.
5. Demande la confirmation du stack (Python/Django/FastAPI, JS/TS/React/Next.js/Angular, Java/Spring Boot, PHP, C...) et de l'architecture (Monolithic, Microservices, Hexagonal, Clean, MVC, Layered, Event-Driven, CQRS...) AVANT toute génération de code.
6. Résume la structure créée et propose le point de départ : Phase 01 — Inception via `/brc`.

## Règles

- N'exécute le script que si les répertoires n'existent pas déjà (idempotent).
- Ne génère aucune spécification ni code ici — uniquement la structure.
- Si le projet est déjà initialisé (docs/ et AGENTS.md présents), le dis et passe directement à la question stack/architecture.
