-- L'encours ventilé par région et par emprunteur doit égaler l'encours total du portefeuille,
-- et un prêt soldé ne doit jamais porter d'encours.
with totaux as (
    select 'mart_portefeuille_kpi' as modele, sum(mt_encours) as mt_encours from {{ ref('mart_portefeuille_kpi') }}
    union all
    select 'mart_risque_geographique', sum(mt_encours) from {{ ref('mart_risque_geographique') }}
    union all
    select 'mart_emprunteur_synthese', sum(mt_encours) from {{ ref('mart_emprunteur_synthese') }}
    union all
    select 'fact_pret', sum(mt_capital_restant_du) from {{ ref('fact_pret') }}
)

select t.modele, t.mt_encours, 'encours différent de fact_pret' as anomalie
from totaux t
cross join (select mt_encours from totaux where modele = 'fact_pret') r
where abs(t.mt_encours - r.mt_encours) > 1

union all

select 'fact_pret', count(*), 'prêts soldés avec encours non nul'
from {{ ref('fact_pret') }}
where est_solde and mt_capital_restant_du <> 0
having count(*) > 0
