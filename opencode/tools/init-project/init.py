#!/usr/bin/env python3
"""init.py — Initialisation projet AGENTS.md, 100% cross-platform (Windows/macOS/Linux).

Remplace le script bash embarqué de /new-project (mkdir -p, heredoc, ln -s) :
  - crée docs/01-inception, 02-elaboration, 03-construction, 04-transition
  - .gitignore idempotent (ajoute les entrées manquantes, sans doublon)
  - AGENTS.md : symlink vers $HOME/AGENTS.md si absent, fallback copie sous
    Windows / sans privilèges — ne touche jamais un fichier ou lien existant
  - copie templates/status.md -> docs/status.md et
    templates/dependency-graph.json -> docs/dependency-graph.json
    uniquement si absents (remplit le titre du statut)

Usage:
    init.py [--project-dir .] [--config-dir $OPENCODE_CONFIG_DIR] [--title "Mon projet"]

Exit 0 = OK, 1 = erreur.
"""
import argparse
import os
import sys
from pathlib import Path

GITIGNORE_ENTRIES = [
    ".env",
    "*.env",
    "build/",
    "dist/",
    "__pycache__/",
    "node_modules/",
    "*.log",
    ".loop-trace/",
]

DOCS_SUBDIRS = [
    "01-inception",
    "02-elaboration",
    "03-construction",
    "04-transition",
]


def resolve_config_dir(explicit=None):
    if explicit:
        return Path(explicit).expanduser()
    env = os.environ.get("OPENCODE_CONFIG_DIR")
    if env:
        return Path(env).expanduser()
    return Path.home() / ".config" / "opencode"


def ensure_docs(project_dir):
    docs = project_dir / "docs"
    for sub in DOCS_SUBDIRS:
        (docs / sub).mkdir(parents=True, exist_ok=True)
    return docs


def ensure_gitignore(project_dir):
    path = project_dir / ".gitignore"
    existing = []
    if path.exists():
        existing = path.read_text(encoding="utf-8").splitlines()
    missing = [e for e in GITIGNORE_ENTRIES if e not in existing]
    if missing:
        with path.open("a", encoding="utf-8", newline="\n") as fh:
            if existing and not existing[-1] == "":
                fh.write("\n")
            for entry in missing:
                fh.write(entry + "\n")
    return missing


def ensure_agents_link(project_dir):
    dest = project_dir / "AGENTS.md"
    if dest.exists() or dest.is_symlink():
        return "exists"
    src = Path.home() / "AGENTS.md"
    try:
        dest.symlink_to(src)
        return "symlink"
    except OSError:
        # Windows sans droits symlink, ou source absente : fallback copie si possible
        try:
            if src.exists():
                dest.write_bytes(src.read_bytes())
                return "copy"
        except OSError:
            pass
        return "skipped"


def copy_templates(project_dir, config_dir, title):
    copied = []
    docs = project_dir / "docs"
    pairs = [
        (config_dir / "templates" / "status.md", docs / "status.md"),
        (config_dir / "templates" / "dependency-graph.json", docs / "dependency-graph.json"),
    ]
    for src, dest in pairs:
        if dest.exists():
            continue
        if not src.exists():
            print(f"AVERTISSEMENT: modèle introuvable : {src}", file=sys.stderr)
            continue
        text = src.read_text(encoding="utf-8")
        if dest.name == "status.md" and title:
            text = text.replace("<Nom du projet>", title)
        dest.write_text(text, encoding="utf-8")
        copied.append(dest.name)
    return copied


def main(argv=None):
    parser = argparse.ArgumentParser(description="Initialise un projet AGENTS.md")
    parser.add_argument("--project-dir", default=".")
    parser.add_argument("--config-dir", default=None)
    parser.add_argument("--title", default=None)
    args = parser.parse_args(argv)

    project_dir = Path(args.project_dir).expanduser().resolve()
    config_dir = resolve_config_dir(args.config_dir)
    title = args.title or project_dir.name

    if not project_dir.exists():
        print(f"ERREUR: répertoire introuvable : {project_dir}", file=sys.stderr)
        return 1

    ensure_docs(project_dir)
    missing = ensure_gitignore(project_dir)
    agents = ensure_agents_link(project_dir)
    copied = copy_templates(project_dir, config_dir, title)

    print(f"Projet : {project_dir}")
    print(f"docs/01-04 : ok")
    print(f".gitignore : {len(missing)} entrée(s) ajoutée(s)" if missing else ".gitignore : déjà à jour")
    print(f"AGENTS.md : {agents}")
    print(f"templates : {', '.join(copied) if copied else 'déjà en place'}")
    print("[OK] Project structure initialized.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
