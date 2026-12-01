#!/usr/bin/env bash
# Provisionne les instructions AI pour un utilisateur precis (Linux / macOS).
# Usage: sudo ./provision-user.sh [username]   (par defaut: utilisateur courant)
# Idempotent : ne cree/ecrase que si contenu different. Ne casse pas l'existant.
set -euo pipefail

USER_NAME="${1:-}"

# Source partagee (deployee par deploy-managed-policy.sh)
if [ "$(uname -s)" = "Darwin" ]; then
  SHARED_DIR="/usr/local/share/opencode"
else
  SHARED_DIR="/etc/opencode"
fi
SHARED_AGENTS="${SHARED_DIR}/AGENTS.md"
SHARED_SKILL="${SHARED_DIR}/unified-process"
TEMPLATE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/templates"
CLAUDE_TEMPLATE="${TEMPLATE_DIR}/claude-entry.md"
CODEX_TEMPLATE="${TEMPLATE_DIR}/codex-entry.md"

if [ ! -f "${SHARED_AGENTS}" ]; then
  echo "ERREUR : source partagee absente (${SHARED_AGENTS}) - lancer d'abord sudo ./deploy-managed-policy.sh" >&2
  exit 1
fi
if [ ! -f "${CLAUDE_TEMPLATE}" ] || [ ! -f "${CODEX_TEMPLATE}" ]; then
  echo "ERREUR : templates absents dans ${TEMPLATE_DIR}" >&2
  exit 1
fi

# Resolution du home de l'utilisateur cible
if [ -z "${USER_NAME}" ]; then
  HOME_DIR="${HOME}"
  USER_NAME="$(id -un)"
else
  HOME_DIR="$(getent passwd "${USER_NAME}" | cut -d: -f6 || true)"
  if [ -z "${HOME_DIR}" ] || [ ! -d "${HOME_DIR}" ]; then
    echo "ERREUR : home introuvable pour '${USER_NAME}'" >&2
    exit 1
  fi
fi

write_if_differs() {
  local target="$1" content="$2"
  mkdir -p "$(dirname "${target}")"
  if [ -f "${target}" ]; then
    if printf '%s' "${content}" | cmp -s - "${target}"; then
      echo "OK    ${target} (deja a jour)"
      return
    fi
  fi
  printf '%s' "${content}" > "${target}"
  echo "CREAT ${target}"
}

# Codex : fichier fusionne (en-tete + methodologie inline, car pas d'import @)
CODEX_HEADER="$(sed "s|{{SHARED_AGENTS}}|${SHARED_AGENTS}|g" "${CODEX_TEMPLATE}")"
CODEX_MERGED="${CODEX_HEADER}
$(cat "${SHARED_AGENTS}")"
write_if_differs "${HOME_DIR}/.codex/AGENTS.md" "${CODEX_MERGED}"

# Claude : import vers la source partagee
CLAUDE_CONTENT="$(sed "s|{{SHARED_AGENTS}}|${SHARED_AGENTS}|g" "${CLAUDE_TEMPLATE}")"
write_if_differs "${HOME_DIR}/.claude/CLAUDE.md" "${CLAUDE_CONTENT}"

# Skills (unified-process)
if [ -d "${SHARED_SKILL}" ] && [ ! -d "${HOME_DIR}/.agents/skills/unified-process" ]; then
  mkdir -p "${HOME_DIR}/.agents/skills"
  cp -R "${SHARED_SKILL}" "${HOME_DIR}/.agents/skills/unified-process"
  echo "CREAT ${HOME_DIR}/.agents/skills/unified-process"
elif [ -d "${SHARED_SKILL}" ]; then
  echo "OK    ${HOME_DIR}/.agents/skills/unified-process (deja present)"
fi

# Droits: la cible doit pouvoir lire/ecrire ses propres fichiers
if [ "$(id -un)" = "root" ]; then
  chown -R "${USER_NAME}" "${HOME_DIR}/.codex/AGENTS.md" "${HOME_DIR}/.claude/CLAUDE.md" 2>/dev/null || true
  [ -d "${HOME_DIR}/.agents/skills/unified-process" ] && chown -R "${USER_NAME}" "${HOME_DIR}/.agents/skills/unified-process" 2>/dev/null || true
fi

echo "Provisioning termine pour : ${USER_NAME} (${HOME_DIR})"