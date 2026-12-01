-- Une ligne par semestre et par année : S1 2026 et S1 2025 sont deux lignes différentes.
-- Clé : année * 10 + numéro du semestre (20262 = S2 2026).
select
    a.annee * 10 + s.num_semestre as id_dim_semestre,
    s.num_semestre,
    'S' || s.num_semestre || ' ' || a.annee as lb_semestre,
    a.id_dim_annee
from {{ ref('dim_annee') }} a
    cross join (select column1 as num_semestre from values (1), (2)) s
