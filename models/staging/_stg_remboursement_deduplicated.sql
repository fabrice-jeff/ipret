with source_remboursement as
(
    select
        case when upper(trim(id_remboursement)) in ('', '-', 'N/A', 'NULL') then null else trim(id_remboursement)  end as id_remboursement,
        case when upper(trim(dt_remboursement)) in ('', '-', 'N/A', 'NULL') then null else trim(dt_remboursement) end as dt_remboursement_raw,
        case when upper(trim(mt_rembourse)) in ('', '-', 'N/A', 'NULL') then null else trim(mt_rembourse) end as mt_rembourse_raw,
        case when upper(trim(mt_capital_paye)) in ('', '-', 'N/A', 'NULL') then null else trim(mt_capital_paye) end as mt_capital_paye_raw,
        case when upper(trim(mt_interet_paye))  in ('', '-', 'N/A', 'NULL') then null else trim(mt_interet_paye) end as mt_interet_paye_raw,
        case when upper(trim(cd_mode_remboursement)) in ('', '-', 'N/A', 'NULL') then null else trim(cd_mode_remboursement) end as cd_mode_remboursement,
        case when upper(trim(id_pret)) in ('', '-', 'N/A', 'NULL') then null else trim(id_pret) end as id_pret
    from {{ source('bronze', 'remboursement') }}
),

-- Étape 2 : typer la date et les montants
cleaned_remboursement as
(
select
    id_remboursement,
    dt_remboursement_raw,
    case
        when regexp_like(dt_remboursement_raw, '[0-9]{2}/[0-9]{2}/[0-9]{4}')     then try_to_date(dt_remboursement_raw, 'DD/MM/YYYY')
        when regexp_like(dt_remboursement_raw, '[0-9]{4}-[0-9]{2}-[0-9]{2}')     then try_to_date(dt_remboursement_raw, 'YYYY-MM-DD')
        when regexp_like(dt_remboursement_raw, '[0-9]{2}-[0-9]{2}-[0-9]{4}')     then try_to_date(dt_remboursement_raw, 'DD-MM-YYYY')
        when regexp_like(dt_remboursement_raw, '[0-9]{2}[.][0-9]{2}[.][0-9]{4}') then try_to_date(dt_remboursement_raw, 'DD.MM.YYYY')
        when regexp_like(dt_remboursement_raw, '[0-9]{2}/[0-9]{2}/[0-9]{2}')     then try_to_date(dt_remboursement_raw, 'DD/MM/YY')  -- siècle déduit par Snowflake (TWO_DIGIT_CENTURY_START = 1970) : 85 -> 1985, 05 -> 2005
    end as dt_remboursement,
    mt_rembourse_raw,
    try_to_decimal(replace(regexp_replace(mt_rembourse_raw, '[^0-9,.-]', ''), ',', '.'), 12, 2)    as mt_rembourse,
    mt_capital_paye_raw,
    try_to_decimal(replace(regexp_replace(mt_capital_paye_raw, '[^0-9,.-]', ''), ',', '.'), 12, 2) as mt_capital_paye,
    mt_interet_paye_raw,
    try_to_decimal(replace(regexp_replace(mt_interet_paye_raw, '[^0-9,.-]', ''), ',', '.'), 12, 2) as mt_interet_paye,
    cd_mode_remboursement,
    id_pret
from source_remboursement
)

select
    *,
    row_number() over (
        partition by id_remboursement
        order by dt_remboursement, id_pret
    ) as rn
from cleaned_remboursement