with cleaned_type_pret as(

    select 
        nullif(trim(cd_type_pret), '') as cd_type_pret,
        nullif(trim(regexp_replace(initcap(lb_type_pret), '\\s+', ' ')), '') as lb_type_pret, 
    from {{ source('bronze', 'type_pret') }}

)

select cd_type_pret, lb_type_pret, row_number() over (partition by cd_type_pret order by cd_type_pret) as rn
from cleaned_type_pret