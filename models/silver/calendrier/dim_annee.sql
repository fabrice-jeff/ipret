-- Niveau le plus haut du calendrier : une ligne par année.
-- Les bornes sont des variables (dbt_project.yml) : 2015 à 2030 couvre les prêts (2016-2026) et les remboursements (2026).
-- La clé est l'année elle-même (2026) : lisible et stable d'un run à l'autre.
with annees as (
    select {{ var('calendar_start_year') }} + row_number() over (order by seq4()) - 1 as annee
    from table(generator(rowcount => {{ var('calendar_end_year') - var('calendar_start_year') + 1 }}))
)
select
    annee as id_dim_annee,
    annee
from annees
