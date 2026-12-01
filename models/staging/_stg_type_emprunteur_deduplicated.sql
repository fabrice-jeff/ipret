with cleaned_type_emprunteur as (
    select nullif(trim(cd_type_emprunteur),'') as cd_type_emprunteur,
           nullif(trim(regexp_replace(initcap(lb_type_emprunteur), '\\s+', ' ')),'') as lb_type_emprunteur
    from {{ source('bronze', 'type_emprunteur') }}
)


select cd_type_emprunteur,lb_type_emprunteur,
    row_number() over (
        partition by cd_type_emprunteur
        order by lb_type_emprunteur
    ) as rn
from cleaned_type_emprunteur