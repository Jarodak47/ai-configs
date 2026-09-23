#!/usr/bin/env python3
"""status.py — Écriture canonique de docs/status.md (anti-erreur manuelle).

Remplace les mises à jour à la main du log d'itérations et des champs
done/next/blocked/waiting/skipped par un outil idempotent et append-only.

Sous-commandes :
    status.py add --project-dir . --livrable BRC --iteration 1
        --verdict FAIL --cause "acteurs manquants" --evidence "reviewer checklist"
    status.py set --project-dir . --done "BRC approuvée" --next "Phase 02"
    status.py set --project-dir . --blocked "tests KO" --phase "03 Construction"

Règles :
  - add : ajoute UNE ligne au tableau Log d'itérations, numérotation auto.
    N'écrase jamais l'historique.
  - set : met à jour les champs d'état courant uniquement.
  - Si docs/status.md absent : erreur propre (passer par init.py / /new-project).

Exit 0 = OK, 1 = erreur.
"""
import argparse
import re
import sys
from pathlib import Path


STATUS_FIELDS = ("Phase", "done", "next", "blocked", "waiting", "skipped")


def status_path(project_dir):
    return Path(project_dir).expanduser().resolve() / "docs" / "status.md"


def cmd_add(args):
    path = status_path(args.project_dir)
    if not path.exists():
        print("ERREUR: docs/status.md introuvable — exécute init.py (/new-project) d'abord.",
              file=sys.stderr)
        return 1
    verdict = args.verdict.upper()
    if verdict not in ("PASS", "FAIL"):
        print("ERREUR: --verdict doit être PASS ou FAIL.", file=sys.stderr)
        return 1
    if verdict == "FAIL" and not args.cause:
        print("ERREUR: --cause obligatoire pour un FAIL.", file=sys.stderr)
        return 1
    if not args.evidence:
        print("ERREUR: --evidence obligatoire (un verdict sans evidence n'existe pas).",
              file=sys.stderr)
        return 1

    lines = path.read_text(encoding="utf-8").splitlines()
    # Trouve le max de la colonne # dans le tableau du log
    max_n = 0
    for line in lines:
        m = re.match(r"^\|\s*(\d+)\s*\|", line)
        if m:
            max_n = max(max_n, int(m.group(1)))
    n = max_n + 1
    cause = args.cause or "—"
    corrige = args.corrige or ("—" if verdict == "PASS" else "non")
    row = (f"| {n} | {args.livrable} | {args.iteration} | {verdict} | "
           f"{cause} | {corrige} | {args.evidence} |")
    # Ajoute après la dernière ligne de tableau existante, sinon en fin de fichier
    last_table = max((i for i, l in enumerate(lines) if l.startswith("|")), default=None)
    if last_table is None:
        lines.append("")
        lines.append(row)
    else:
        lines.insert(last_table + 1, row)
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"Ligne {n} ajoutee : {args.livrable} iteration {args.iteration} -> {verdict}")
    return 0


def cmd_set(args):
    path = status_path(args.project_dir)
    if not path.exists():
        print("ERREUR: docs/status.md introuvable — exécute init.py (/new-project) d'abord.",
              file=sys.stderr)
        return 1
    updates = {f: getattr(args, f) for f in ("Phase", "done", "next", "blocked",
                                            "waiting", "skipped") if getattr(args, f) is not None}
    if not updates:
        print("ERREUR: rien à mettre à jour (passe --done/--next/--blocked/...).",
              file=sys.stderr)
        return 1
    lines = path.read_text(encoding="utf-8").splitlines()
    out = []
    for line in lines:
        replaced = False
        for field, value in updates.items():
            if f"**{field}**" in line or re.match(rf"^-\s*{re.escape(field)}\s*:", line):
                out.append(f"- **{field}** : {value}")
                replaced = True
                break
        if not replaced:
            out.append(line)
    path.write_text("\n".join(out) + "\n", encoding="utf-8")
    print("État mis à jour : " + ", ".join(f"{k}={v}" for k, v in updates.items()))
    return 0


def main(argv=None):
    parser = argparse.ArgumentParser(description="Écriture canonique de docs/status.md")
    parser.add_argument("--project-dir", default=".")
    sub = parser.add_subparsers(dest="command", required=True)

    p_add = sub.add_parser("add", help="Ajoute une ligne au log d'itérations")
    p_add.add_argument("--livrable", required=True)
    p_add.add_argument("--iteration", required=True)
    p_add.add_argument("--verdict", required=True)
    p_add.add_argument("--cause", default=None)
    p_add.add_argument("--corrige", default=None)
    p_add.add_argument("--evidence", required=True)

    p_set = sub.add_parser("set", help="Met à jour l'état courant")
    for field in ("Phase", "done", "next", "blocked", "waiting", "skipped"):
        p_set.add_argument(f"--{field}", default=None)

    args = parser.parse_args(argv)
    if args.command == "add":
        return cmd_add(args)
    return cmd_set(args)


if __name__ == "__main__":
    sys.exit(main())
