with cleaned_statut_emprunteur as
(
select nullif(trim(cd_statut_emprunteur),'') as cd_statut_emprunteur,
       nullif(trim(regexp_replace(initcap(lb_statut_emprunteur), '\\s+', ' ')),'') as lb_statut_emprunteur
from {{ source('bronze', 'statut_emprunteur')}}
)
select *,
    row_number() over (
        partition by cd_statut_emprunteur
        order by lb_statut_emprunteur
    ) as rn
from cleaned_statut_emprunteur