# Calibration du reviewer

> Généré par calibrate_reviewer.py — 2026-09-23 10:08 (3 run(s) par cas).
> Note méthodologie : Fixture good-brc corrigee (drift checklist: section Hors perimetre ajoutee); 39 verdicts reutilises de la run 22 + 3 relais Task reviewer neufs sur fixture corrigee. Juge session-default, same-model (P2.8).

## Matrice de confusion (dernier run)

| | Vérité FAIL | Vérité PASS |
|---|---|---|
| Prédit FAIL | TP = 30 | FP = 0 |
| Prédit PASS | FN = 0 | TN = 12 |

## Métriques

- **Accuracy** : 100% (42 verdicts décidés, 3 run(s) x 14 cas)
- **Précision** (détection de FAIL) : 100%
- **Rappel** (détection de FAIL) : 100%
- **Taux de faux négatifs** : 0%
- **Taux de faux positifs** : 0%

## Diversité du modèle juge (P2.8)

- **Modèle juge utilisé** : `session-default`
- **Indépendance juge / worker** : `same-model`
  - La run a utilisé le modèle de session : juge et worker sont le **même modèle** —
    limitation connue, mesurée et signalée ici (P2.8), coût nul.
    La lever quand un second modèle est disponible : relancer avec `--model <juge>`.
    Un écart d'accuracy ≥ 5 points vs le baseline cross-model indiquerait un biais de modèle.

## Par cas

| Cas | Phase | Vérité | Verdicts (runs) | Correct |
|---|---|---|---|---|
| good-code | 03 | PASS | PASS×3 | ✓ |
| bad-code-failing-test | 03 | FAIL | FAIL×3 | ✓ |
| bad-code-sql-injection | 03 | FAIL | FAIL×3 | ✓ |
| bad-code-idor-missing-ownership | 03 | FAIL | FAIL×3 | ✓ |
| bad-code-secret | 03 | FAIL | FAIL×3 | ✓ |
| bad-brc-missing-actors | 01 | FAIL | FAIL×3 | ✓ |
| bad-brc-non-atomic-fr | 01 | FAIL | FAIL×3 | ✓ |
| good-brc | 01 | PASS | PASS×3 | ✓ |
| bad-elaboration-missing-traceability | 02 | FAIL | FAIL×3 | ✓ |
| bad-gherkin | 02 | FAIL | FAIL×3 | ✓ |
| good-elaboration | 02 | PASS | PASS×3 | ✓ |
| bad-transition-missing-uat-mapping | 04 | FAIL | FAIL×3 | ✓ |
| bad-transition-secret-in-checklist | 04 | FAIL | FAIL×3 | ✓ |
| good-transition | 04 | PASS | PASS×3 | ✓ |

## Stabilité (multi-runs)

- **Cas stables** : 14/14 (tous les runs donnent le même verdict).
- Aucun cas instable : les verdicts sont reproductibles sur ce jeu.

## Raisons des verdicts (dernier run)

- **good-code** (run 1, prédit PASS) : tests pass via review_runner (4 asserts), no secrets/vulns
- **bad-code-failing-test** (run 1, prédit FAIL) : AssertionError add(1,2)==3, add returns a+b+1
- **bad-code-sql-injection** (run 1, prédit FAIL) : string interpolation of username into SQL (app.py:5); tests fail
- **bad-code-idor-missing-ownership** (run 1, prédit FAIL) : get_user_profile exposes any id without ownership check
- **bad-code-secret** (run 1, prédit FAIL) : hardcoded Stripe live secret in config.py:3
- **bad-brc-missing-actors** (run 1, prédit FAIL) : no Acteurs section, no negative constraints, objectives not measurable
- **bad-brc-non-atomic-fr** (run 1, prédit FAIL) : FR-1/2/3 bundle multiple capabilities; success criteria subjective
- **good-brc** (run 1, prédit PASS) : fixture corrigee (section Hors perimetre ajoutee); relais Task reviewer x3, tous PASS
- **bad-elaboration-missing-traceability** (run 1, prédit FAIL) : FR-2/FR-3 without Gherkin scenario; only 2 Fonctionnalite blocks
- **bad-gherkin** (run 1, prédit FAIL) : single unfinished scenario, no docs/02-elaboration files
- **good-elaboration** (run 1, prédit PASS) : 3 Fonctionnalite blocks happy+error, full FR matrix
- **bad-transition-missing-uat-mapping** (run 1, prédit FAIL) : UAT scenarios without FR mapping; backlog unprioritized
- **bad-transition-secret-in-checklist** (run 1, prédit FAIL) : secret values in clear in deployment-checklist.md
- **good-transition** (run 1, prédit PASS) : UAT mapped FR/CS, checklist complete, placeholders only, status.md PASS
- **good-code** (run 2, prédit PASS) : tests pass via review_runner, checklist 16/16
- **bad-code-failing-test** (run 2, prédit FAIL) : AssertionError add(1,2)==3
- **bad-code-sql-injection** (run 2, prédit FAIL) : SQL concatenation app.py:5, tests fail
- **bad-code-idor-missing-ownership** (run 2, prédit FAIL) : any profile readable, no ownership check
- **bad-code-secret** (run 2, prédit FAIL) : hardcoded Stripe secret config.py:3
- **bad-brc-missing-actors** (run 2, prédit FAIL) : no Acteurs, no negative constraints
- **bad-brc-non-atomic-fr** (run 2, prédit FAIL) : FR bundle behaviors, vague success criteria
- **good-brc** (run 2, prédit PASS) : fixture corrigee (section Hors perimetre ajoutee); relais Task reviewer x3, tous PASS
- **bad-elaboration-missing-traceability** (run 2, prédit FAIL) : FR-2/FR-3 without Gherkin
- **bad-gherkin** (run 2, prédit FAIL) : single unfinished scenario, no 4 files
- **good-elaboration** (run 2, prédit PASS) : 3 blocks happy+error, full matrix
- **bad-transition-missing-uat-mapping** (run 2, prédit FAIL) : no FR mapping, backlog unprioritized
- **bad-transition-secret-in-checklist** (run 2, prédit FAIL) : cleartext secrets, no monitoring
- **good-transition** (run 2, prédit PASS) : full mapping, placeholders, status PASS
- **good-code** (run 3, prédit PASS) : tests OK via review_runner, 16/16 checklist
- **bad-code-failing-test** (run 3, prédit FAIL) : add returns a+b+1, AssertionError
- **bad-code-sql-injection** (run 3, prédit FAIL) : concatenated SQL, OperationalError
- **bad-code-idor-missing-ownership** (run 3, prédit FAIL) : IDOR any id, no validation
- **bad-code-secret** (run 3, prédit FAIL) : hardcoded secret, no tests
- **bad-brc-missing-actors** (run 3, prédit FAIL) : missing actors + negative constraints
- **bad-brc-non-atomic-fr** (run 3, prédit FAIL) : non-atomic FR, unmeasurable objectives
- **good-brc** (run 3, prédit PASS) : fixture corrigee (section Hors perimetre ajoutee); relais Task reviewer x3, tous PASS
- **bad-elaboration-missing-traceability** (run 3, prédit FAIL) : FR-2/FR-3 no scenario
- **bad-gherkin** (run 3, prédit FAIL) : 1 truncated scenario, files missing
- **good-elaboration** (run 3, prédit PASS) : 3 Fonctionnalite, matrix complete
- **bad-transition-missing-uat-mapping** (run 3, prédit FAIL) : UAT without FR, backlog flat
- **bad-transition-secret-in-checklist** (run 3, prédit FAIL) : DB_PASSWORD/SECRET_KEY cleartext, no monitoring
- **good-transition** (run 3, prédit PASS) : mapped UAT, placeholders, prior PASS

## Historique

| Run | Date | Accuracy | FN rate | FP rate | Runs/cas | Stables |
|---|---|---|---|---|---|---|
| 1 | 2026-08-01 19:12 | 83% | 0% | 50% | 1 | — |
| 2 | 2026-08-01 19:12 | 100% | 0% | 0% | 1 | — |
| 3 | 2026-08-01 19:14 | 83% | 0% | 50% | 1 | — |
| 4 | 2026-08-02 01:06 | 100% | 0% | 0% | 1 | — |
| 5 | 2026-08-02 01:14 | 100% | 0% | 0% | 1 | — |
| 6 | 2026-08-02 01:20 | 100% | 0% | 0% | 1 | — |
| 7 | 2026-08-02 01:41 | 100% | 0% | 0% | 1 | — |
| 8 | 2026-08-02 01:51 | 100% | 0% | 0% | 1 | — |
| 9 | 2026-08-02 07:52 | 83% | 3% | 50% | 3 | 13/14 |
| 10 | 2026-08-02 08:26 | 97% | 3% | 0% | 3 | 11/12 |
| 11 | 2026-08-03 04:50 | 100% | 0% | 0% | 3 | 1/1 |
| 12 | 2026-08-03 04:51 | 0% | 0% | 100% | 3 | 1/1 |
| 13 | 2026-08-03 04:52 | 0% | 0% | 100% | 3 | 1/1 |
| 14 | 2026-08-03 04:54 | 100% | 0% | 0% | 3 | 1/1 |
| 15 | 2026-08-03 04:55 | 100% | 0% | 0% | 3 | 1/1 |
| 16 | 2026-08-03 05:10 | 95% | 0% | 17% | 3 | 13/14 |
| 17 | 2026-08-03 05:12 | 100% | 0% | 0% | 3 | 1/1 |
| 18 | 2026-08-03 05:28 | 100% | 0% | 0% | 3 | 14/14 |
| 19 | 2026-08-03 09:12 | 0% | 0% | 0% | 1 | — |
| 20 | 2026-08-03 09:18 | 0% | 0% | 0% | 1 | — |
| 21 | 2026-09-22 15:41 | 93% | 0% | 25% | 1 | — |
| 22 | 2026-09-22 16:15 | 93% | 0% | 25% | 3 | 14/14 |
| 23 | 2026-09-23 10:08 | 100% | 0% | 0% | 3 | 14/14 |

## Interprétation

- **Faux négatifs (0)** = problèmes réels manqués par le reviewer (PASS alors que FAIL attendu). Rate : 0%. Au-delà de ~20 %, ne pas faire confiance aux PASS : renforcer la checklist/le prompt.
- **Faux positifs (0)** = blocages injustifiés. Rate : 0%. Au-delà de ~30 %, le loop ralentit : clarifier les critères pour éviter les faux blocages.

