# ipret — entrepôt de données de prêts (dbt + Snowflake)

## Architecture

| Couche | Schéma | Matérialisation | Contenu |
| --- | --- | --- | --- |
| bronze | `BRONZE` | tables chargées par Talend | données brutes (texte) |
| staging | schéma cible | vues (+ tables incrémentales de rejets) | nettoyage, typage, dédoublonnage, `stg_*_rejected` |
| silver | `SILVER` | tables | modèle en étoile / flocon |
| gold | `GOLD` | tables | marts analytiques |

### Silver
- Dimensions de référence : `dim_type_pret`, `dim_statut_pret`, `dim_type_emprunteur`, `dim_statut_emprunteur`,
  `dim_mode_remboursement`, `dim_periodicite_remboursement`. Clé = hash du code naturel, plus un membre `Inconnu` (`'-1'`).
- `dim_zone_geographique` : grain code postal (seed `file_zone_geographique`).
- `dim_emprunteur` : FK vers type, statut et zone.
- `dim_date` : calendrier journalier, clé `YYYYMMDD`.
- `fact_pret` : un prêt par ligne, avec l'échéancier théorique (annuités constantes), le capital restant dû à la date de référence et le cumul des remboursements.
- `fact_remboursement` : un remboursement par ligne.

### Gold
- `mart_pret_detail` : table large dénormalisée (base BI).
- `mart_production_mensuelle` : production par mois, type de prêt et région.
- `mart_remboursements_mensuels` : encaissements par mois, mode et type de prêt.
- `mart_portefeuille_kpi` : encours et taux d'impayés par type de prêt.
- `mart_emprunteur_synthese` : vue 360 de l'emprunteur.
- `mart_risque_geographique` : risque par région et département.

## Variables (`dbt_project.yml`)
- `date_reference` : date de calcul de l'encours et de l'âge (`current_date()` par défaut).
  Exemple : `dbt build --vars '{date_reference: "2026-09-30"}'`
- `dim_date_debut` / `dim_date_fin` : bornes du calendrier.
- `cd_statut_pret_en_cours` / `_solde` / `_impaye` : codes de statut utilisés pour les indicateurs.

## Lancer
```bash
dbt deps
dbt build            # seeds + modèles + tests
dbt docs generate && dbt docs serve
```

## Tests (environ 280, tous lancés par `dbt build`)

| Niveau | Fichier | Contenu | Sévérité |
| --- | --- | --- | --- |
| bronze | `models/staging/_source.yml` | table non vide, clés uniques et non nulles, fraîcheur (`dbt source freshness`) | warn (error si table vide) |
| seed | `seeds/_seeds.yml` | non vide, codes renseignés | warn |
| staging | `models/staging/_staging.yml` | réconciliation bronze = valides + rejets, clés, plages de valeurs, formats, tables de rejets | error (FK en warn) |
| silver | `models/silver/_silver.yml` | clés, FK vers les dimensions, règles métier (capital + intérêts = montant, capital restant dû ≤ montant emprunté…) | error |
| gold | `models/gold/_gold.yml` | unicité du grain des marts, plages de valeurs | error |
| transverse | `tests/reconciliation/` | nombres et montants identiques de staging à gold, cohérence de l'encours | error |

Tests génériques maison : `tests/generic/test_rows_accounted_for.sql` et `tests/generic/test_not_empty.sql`.
Les avertissements sur bronze sont attendus : ce sont les doublons de la source, écartés en staging.

## Points connus
- Les libellés accentués des tables de référence bronze contiennent le caractère `U+FFFD` (`Pr�t`) :
  l'encodage a été perdu à l'ingestion Talend. La correction doit se faire dans Talend, en lisant les fichiers dans leur encodage d'origine (ISO-8859-1 / Windows-1252).
- La source `remboursement` ne couvre qu'une fenêtre récente (août–septembre 2026). L'encours est donc calculé
  de façon théorique à partir du contrat, et non à partir de la somme des remboursements.
