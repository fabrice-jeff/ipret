with communes_par_departement as (
    select code_postal, code_department, count(*) as nb_communes
    from {{ ref('stg_file_zone_geographique') }}
    group by code_postal, code_department
),
departement_principal as (
    select code_postal, code_department
    from communes_par_departement
    qualify row_number() over (partition by code_postal order by nb_communes desc, code_department) = 1
)
select
    row_number() over (order by cp.code_postal) as id_dim_code_postal,
    cp.code_postal as cd_postal,
    d.id_dim_department
from departement_principal cp
    inner join {{ ref('dim_department') }} d on d.cd_department = cp.code_department
