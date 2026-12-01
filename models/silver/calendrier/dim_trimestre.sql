-- Une ligne par trimestre et par année. Les trimestres 1-2 sont dans le semestre 1, 3-4 dans le semestre 2.
-- Clé : année * 10 + numéro du trimestre (20263 = T3 2026).
select
    a.annee * 10 + t.num_trimestre as id_dim_trimestre,
    t.num_trimestre,
    'T' || t.num_trimestre || ' ' || a.annee as lb_trimestre,
    s.id_dim_semestre
from {{ ref('dim_semestre') }} s
    inner join {{ ref('dim_annee') }} a on a.id_dim_annee = s.id_dim_annee
    inner join (select column1 as num_trimestre from values (1), (2), (3), (4)) t
        on ceil(t.num_trimestre / 2) = s.num_semestre
