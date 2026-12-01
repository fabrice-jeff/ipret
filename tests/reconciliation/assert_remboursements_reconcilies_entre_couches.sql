-- Le nombre et les montants des remboursements doivent être identiques entre staging, silver et gold.
with mesures as (
    select 'stg_remboursement' as modele, count(*) as nb, sum(mt_rembourse) as mt_rembourse,
           sum(mt_capital_paye) as mt_capital, sum(mt_interet_paye) as mt_interet
    from {{ ref('stg_remboursement') }}
    union all
    select 'fact_remboursement', count(*), sum(mt_rembourse), sum(mt_capital_paye), sum(mt_interet_paye)
    from {{ ref('fact_remboursement') }}
    union all
    select 'fact_pret (cumuls)', sum(nb_remboursements), sum(mt_total_rembourse), sum(mt_total_capital_paye), sum(mt_total_interet_paye)
    from {{ ref('fact_pret') }}
    union all
    select 'mart_remboursements_mensuels', sum(nb_remboursements), sum(mt_total_rembourse), sum(mt_total_capital_paye), sum(mt_total_interet_paye)
    from {{ ref('mart_remboursements_mensuels') }}
),

reference as (
    select * from mesures where modele = 'stg_remboursement'
)

select m.*
from mesures m
cross join reference r
where m.nb <> r.nb
   or abs(m.mt_rembourse - r.mt_rembourse) > 0.01
   or abs(m.mt_capital   - r.mt_capital)   > 0.01
   or abs(m.mt_interet   - r.mt_interet)   > 0.01
