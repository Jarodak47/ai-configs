---
description: "Mode Rapide : explication, diagnostic ou micro-correction reversible sans gates ni log status.md. Usage : /quick <demande>"
agent: build
---

# Intervention rapide (hors boucle)

Pour les tâches à faible risque et réversibles : explication, diagnostic,
typo, correction ciblée d'un seul fichier, commit/branch suggestion.
Aucune gate, aucune écriture dans `docs/status.md`, aucune trace loop.

Demande : $ARGUMENTS

## Routeur auto (à appliquer avant toute tâche)

1. Si la demande touche UN SEUL fichier, est réversible (`git checkout` suffit),
   et ne change ni contrat, ni architecture, ni portée → reste ici (Mode Rapide).
2. Sinon → bascule vers la boucle : `/brc`, `/elaboration`, `/construction`,
   `/transition` ou `/pipeline` selon la phase, avec gates et `status.py`.
3. En cas de doute : pose UNE question de cadrage, puis route.

## Étapes

1. Lis le fichier / la zone concernée (pas tout le repo).
2. Diagnostique ou corrige de façon ciblée (diff minimal).
3. Vérifie immédiatement : exécute le test/lint du fichier touché
   (ou `php -l`, `python -m py_compile`, `node --check` selon le stack).
   "Fait" = vérifié, pas "semble bon".
4. Résume en 3 lignes max : cause → fix → vérification.
5. Si la correction révèle un problème structural (architecture, contrat,
   périmètre) → stoppe et propose la commande de boucle adaptée.

## Règles

- Ne jamais toucher `docs/status.md`, `docs/blockers.md` ni le graphe de dépendances.
- Ne jamais lancer `reviewer`, `guard.py` ni les scans — le volume ne le justifie pas.
- Un seul fichier par run. Au-delà → `/construction`.
- Si $ARGUMENTS est vide, demande ce qu'il faut diagnostiquer/corriger.
