{{ config(alias='dim_calendar') }}
-- Étoile : les 5 niveaux du calendrier SILVER (jour > mois > trimestre > semestre > année) sont aplatis
-- dans une seule table. Power BI filtre par mois ou par année sans jointure.
-- Comme chez le prof, on ne garde que les jours entre la plus petite et la plus grande date des faits.
-- Ici il y a deux faits et trois dates : date du prêt, date du remboursement, date du prêt reprise sur le remboursement.
with dates_des_faits as (
    select id_dim_calendar as id_date from {{ ref('fact_pret') }}
    union all
    select id_dim_calendar_remboursement from {{ ref('fact_remboursement') }}
    union all
    select id_dim_calendar_pret from {{ ref('fact_remboursement') }}
),
select_min_max_date as (
    select min(id_date) as min_dt, max(id_date) as max_dt
    from dates_des_faits
)
select
    c.id_dim_calendar,
    c.dt_calendar,
    c.num_jour,
    c.lb_jour_semaine,
    m.id_dim_mois,          -- 202608 : sert de clé de tri pour lb_mois dans Power BI
    m.num_mois,
    m.lb_mois,
    t.num_trimestre,
    t.lb_trimestre,
    s.num_semestre,
    s.lb_semestre,
    a.annee
from {{ ref('dim_calendar') }} c
    inner join {{ ref('dim_mois') }} m on m.id_dim_mois = c.id_dim_mois
    inner join {{ ref('dim_trimestre') }} t on t.id_dim_trimestre = m.id_dim_trimestre
    inner join {{ ref('dim_semestre') }} s on s.id_dim_semestre = t.id_dim_semestre
    inner join {{ ref('dim_annee') }} a on a.id_dim_annee = s.id_dim_annee
    inner join select_min_max_date mmd
        on c.id_dim_calendar between mmd.min_dt and mmd.max_dt
