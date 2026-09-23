#!/usr/bin/env bash
# Deploie la managed policy Claude Code (machine-wide) pour Linux / macOS.
# Usage: sudo ./deploy-managed-policy.sh   (root requis pour ecrire dans /etc ou /Library)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SOURCE_AGENTS="${REPO_ROOT}/AGENTS.md"
SOURCE_SKILL="${REPO_ROOT}/codex/skills/unified-process"

OS_NAME="$(uname -s)"
if [ "${OS_NAME}" = "Darwin" ]; then
  SHARED_DIR="/usr/local/share/opencode"
  MANAGED_DIR="/Library/Application Support/ClaudeCode"
else
  SHARED_DIR="/etc/opencode"
  MANAGED_DIR="/etc/claude-code"
fi

SHARED_AGENTS="${SHARED_DIR}/AGENTS.md"

if [ "$(id -u)" -ne 0 ]; then
  echo "ERREUR : script a lancer en root (sudo)." >&2
  exit 1
fi
if [ ! -f "${SOURCE_AGENTS}" ]; then
  echo "ERREUR : ${SOURCE_AGENTS} introuvable." >&2
  exit 1
fi

# 1. Source partagee (lisible par tous, source de verite = repo)
mkdir -p "${SHARED_DIR}"
if ! cmp -s "${SOURCE_AGENTS}" "${SHARED_AGENTS}"; then
  cp -f "${SOURCE_AGENTS}" "${SHARED_AGENTS}"
  echo "SYNC  ${SHARED_AGENTS}"
else
  echo "OK    ${SHARED_AGENTS} (deja a jour)"
fi

if [ -d "${SOURCE_SKILL}" ] && [ ! -d "${SHARED_DIR}/unified-process" ]; then
  cp -R "${SOURCE_SKILL}" "${SHARED_DIR}/unified-process"
  echo "SYNC  ${SHARED_DIR}/unified-process"
elif [ -d "${SOURCE_SKILL}" ]; then
  echo "OK    ${SHARED_DIR}/unified-process (deja present)"
fi

# 2. Managed policy CLAUDE.md (importe la source partagee; mac: chemin avec espace)
MANAGED_CONTENT="@${SHARED_AGENTS}

# Methode globale - managed policy (tous utilisateurs de la machine)

Suis Unified Process AI (modes Rapide / Standard / Rigoureux, phases 01-04, gates, tracabilite).
Quand on te demande quel workflow tu suis, decris-le depuis AGENTS.md ci-dessus.
Applique-le sans le reciter : annonce juste le mode et la phase en une ligne au debut de chaque tache.
"

mkdir -p "${MANAGED_DIR}"
MANAGED_FILE="${MANAGED_DIR}/CLAUDE.md"
printf '%s' "${MANAGED_CONTENT}" > "${MANAGED_FILE}"
echo "OK    ${MANAGED_FILE} (managed policy)"

echo "Deploiement machine-wide terminé :"
echo "  shared : ${SHARED_AGENTS}"
echo "  managed policy : ${MANAGED_FILE}"