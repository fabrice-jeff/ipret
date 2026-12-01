-- Une ligne par mois et par année. Les mois 1-3 sont dans le trimestre 1, 4-6 dans le 2, etc.
-- Clé : année * 100 + numéro du mois (202608 = Août 2026).
select
    a.annee * 100 + m.num_mois as id_dim_mois,
    m.num_mois,
    m.lb_nom_mois || ' ' || a.annee as lb_mois,
    t.id_dim_trimestre
from {{ ref('dim_trimestre') }} t
    inner join {{ ref('dim_semestre') }} s on s.id_dim_semestre = t.id_dim_semestre
    inner join {{ ref('dim_annee') }} a on a.id_dim_annee = s.id_dim_annee
    inner join (
        select column1 as num_mois, column2 as lb_nom_mois
        from values (1, 'Janvier'), (2, 'Février'), (3, 'Mars'), (4, 'Avril'), (5, 'Mai'), (6, 'Juin'),
                    (7, 'Juillet'), (8, 'Août'), (9, 'Septembre'), (10, 'Octobre'), (11, 'Novembre'), (12, 'Décembre')
    ) m on ceil(m.num_mois / 3) = t.num_trimestre
