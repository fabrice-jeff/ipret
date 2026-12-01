-- Tous les emprunteurs valides doivent être présents en silver (hors membre 'Inconnu') et dans la synthèse gold.
with mesures as (
    select 'stg_emprunteur' as modele, count(*) as nb from {{ ref('stg_emprunteur') }}
    union all
    select 'dim_emprunteur', count(*) from {{ ref('dim_emprunteur') }} where id_dim_emprunteur <> {{ unknown_key() }}
    union all
    select 'mart_emprunteur_synthese', count(*) from {{ ref('mart_emprunteur_synthese') }}
)

select m.*
from mesures m
cross join (select nb from mesures where modele = 'stg_emprunteur') r
where m.nb <> r.nb
