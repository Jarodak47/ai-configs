#!/usr/bin/env python3
"""Append gate results to docs/status.md (append-only; never hand-edit the log).

Usage:
    status.py --project-dir <path> add --livrable <name> --iteration <n> \
        --verdict <PASS|FAIL> --cause "<cause if FAIL>" --evidence "<proof>"

Exit 0 on success, 1 on usage errors. All console output is ASCII-safe.
"""

import argparse
import re
import sys
from pathlib import Path


def status_path(project_dir):
    return Path(project_dir).expanduser().resolve() / "docs" / "status.md"


def main(argv=None):
    parser = argparse.ArgumentParser(description="Append a gate result to docs/status.md")
    parser.add_argument("--project-dir", default=".")
    parser.add_argument("command", choices=["add"])
    parser.add_argument("--livrable", required=True)
    parser.add_argument("--iteration", required=True)
    parser.add_argument("--verdict", required=True)
    parser.add_argument("--cause", default=None)
    parser.add_argument("--corrige", default=None)
    parser.add_argument("--evidence", required=True)
    args = parser.parse_args(argv)

    path = status_path(args.project_dir)
    if not path.exists():
        print("ERROR: docs/status.md not found - run init_project.py first", file=sys.stderr)
        return 1
    verdict = args.verdict.upper()
    if verdict not in ("PASS", "FAIL"):
        print("ERROR: --verdict must be PASS or FAIL", file=sys.stderr)
        return 1
    if verdict == "FAIL" and not args.cause:
        print("ERROR: --cause is required for FAIL", file=sys.stderr)
        return 1
    if not args.evidence:
        print("ERROR: --evidence is required (a verdict without evidence does not exist)",
              file=sys.stderr)
        return 1

    lines = path.read_text(encoding="utf-8").splitlines()
    max_n = 0
    for line in lines:
        match = re.match(r"^\|\s*(\d+)\s*\|", line)
        if match:
            max_n = max(max_n, int(match.group(1)))
    row = (f"| {max_n + 1} | {args.livrable} | {args.iteration} | {verdict} | "
           f"{args.cause or '-'} | {args.corrige or ('-' if verdict == 'PASS' else 'no')} | "
           f"{args.evidence} |")
    table_lines = [i for i, line in enumerate(lines) if line.startswith("|")]
    if not table_lines:
        lines.append("")
        lines.append(row)
    else:
        lines.insert(table_lines[-1] + 1, row)
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"appended row {max_n + 1}: {args.livrable} iteration {args.iteration} -> {verdict}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
