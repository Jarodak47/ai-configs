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

CLAUDE_IMPORT="@${SHARED_AGENTS}"
CLAUDE_CONTENT="${CLAUDE_IMPORT}

# Methode globale - provisionne machine-wide (source partagee ${SHARED_AGENTS})

Suis Unified Process AI (modes Rapide / Standard / Rigoureux, phases 01-04, gates, tracabilite).
Quand on te demande quel workflow tu suis, decris-le depuis AGENTS.md ci-dessus.
Applique-le sans le reciter : annonce juste le mode et la phase en une ligne au debut de chaque tache.
"

if [ ! -f "${SHARED_AGENTS}" ]; then
  echo "ERREUR : source partagee absente (${SHARED_AGENTS}) - lancer d'abord sudo ./deploy-managed-policy.sh" >&2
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

copy_if_differs() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "${dst}")"
  if [ -f "${dst}" ]; then
    if cmp -s "${src}" "${dst}"; then
      echo "OK    ${dst} (deja a jour)"
      return
    fi
  fi
  cp -f "${src}" "${dst}"
  echo "CREAT ${dst}"
}

# Codex : copie complete (Codex n'a pas d'import @)
copy_if_differs "${SHARED_AGENTS}" "${HOME_DIR}/.codex/AGENTS.md"

# Claude : import vers la source partagee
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

echo "Provisioning terminé pour : ${USER_NAME} (${HOME_DIR})"