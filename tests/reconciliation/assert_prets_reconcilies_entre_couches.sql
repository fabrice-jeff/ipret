-- Le nombre de prêts et le montant total prêté doivent être identiques du staging jusqu'aux marts gold.
-- Renvoie une ligne par modèle qui diverge de stg_pret.
with mesures as (
    select 'stg_pret' as modele, count(*) as nb_prets, sum(mt_pret) as mt_total from {{ ref('stg_pret') }}
    union all
    select 'fact_pret', count(*), sum(mt_pret) from {{ ref('fact_pret') }}
    union all
    select 'mart_pret_detail', count(*), sum(mt_pret) from {{ ref('mart_pret_detail') }}
    union all
    select 'mart_portefeuille_kpi', sum(nb_prets), sum(mt_total_prete) from {{ ref('mart_portefeuille_kpi') }}
    union all
    select 'mart_production_mensuelle', sum(nb_prets), sum(mt_total_prete) from {{ ref('mart_production_mensuelle') }}
    union all
    select 'mart_risque_geographique', sum(nb_prets), sum(mt_total_prete) from {{ ref('mart_risque_geographique') }}
    union all
    select 'mart_emprunteur_synthese', sum(nb_prets), sum(mt_total_emprunte) from {{ ref('mart_emprunteur_synthese') }}
),

reference as (
    select nb_prets, mt_total from mesures where modele = 'stg_pret'
)

select m.*, r.nb_prets as nb_prets_attendu, r.mt_total as mt_total_attendu
from mesures m
cross join reference r
where m.nb_prets <> r.nb_prets
   or abs(m.mt_total - r.mt_total) > 0.01
