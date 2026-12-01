-- Une ligne par département, relié à sa région (méthode du prof).
with distinct_department as (
    select distinct code_department, department_name, code_region
    from {{ ref('stg_file_zone_geographique') }}
),
deduplicated_department as (
    select code_department, department_name, code_region,
        row_number() over (partition by code_department order by department_name) as rn
    from distinct_department
)
select
    row_number() over (order by d.code_department) as id_dim_department,
    d.code_department as cd_department,
    d.department_name as lb_department,
    r.id_dim_region
from deduplicated_department d
    inner join {{ ref('dim_region') }} r on r.cd_region = d.code_region
where d.rn = 1