with source_pret as
(
select
    case when upper(trim(id_pret))                      in ('', '-', 'N/A', 'NULL') then null else trim(id_pret)                      end as id_pret,
    case when upper(trim(dt_pret))                      in ('', '-', 'N/A', 'NULL') then null else trim(dt_pret)                      end as dt_pret_raw,
    case when upper(trim(mt_pret))                      in ('', '-', 'N/A', 'NULL') then null else trim(mt_pret)                      end as mt_pret_raw,
    case when upper(trim(nb_duree_remboursement))       in ('', '-', 'N/A', 'NULL') then null else trim(nb_duree_remboursement)       end as nb_duree_remboursement_raw,
    case when upper(trim(tx_interet_pret))              in ('', '-', 'N/A', 'NULL') then null else trim(tx_interet_pret)              end as tx_interet_pret_raw,
    case when upper(trim(cd_type_pret))                 in ('', '-', 'N/A', 'NULL') then null else trim(cd_type_pret)                 end as cd_type_pret,
    case when upper(trim(id_emprunteur))                in ('', '-', 'N/A', 'NULL') then null else trim(id_emprunteur)                end as id_emprunteur,
    case when upper(trim(cd_statut_pret))               in ('', '-', 'N/A', 'NULL') then null else trim(cd_statut_pret)               end as cd_statut_pret,
    case when upper(trim(cd_periodicite_remboursement)) in ('', '-', 'N/A', 'NULL') then null else trim(cd_periodicite_remboursement) end as cd_periodicite_remboursement
from {{ source('bronze','pret') }}
),

cleaned_pret as
(
select
    id_pret,
    dt_pret_raw,   
    case
        when regexp_like(dt_pret_raw, '[0-9]{2}/[0-9]{2}/[0-9]{4}')     then try_to_date(dt_pret_raw, 'DD/MM/YYYY')
        when regexp_like(dt_pret_raw, '[0-9]{4}-[0-9]{2}-[0-9]{2}')     then try_to_date(dt_pret_raw, 'YYYY-MM-DD')
        when regexp_like(dt_pret_raw, '[0-9]{2}-[0-9]{2}-[0-9]{4}')     then try_to_date(dt_pret_raw, 'DD-MM-YYYY')
        when regexp_like(dt_pret_raw, '[0-9]{2}[.][0-9]{2}[.][0-9]{4}') then try_to_date(dt_pret_raw, 'DD.MM.YYYY')
        when regexp_like(dt_pret_raw, '[0-9]{2}/[0-9]{2}/[0-9]{2}')     then try_to_date(dt_pret_raw, 'DD/MM/YY')  -- siècle déduit par Snowflake (TWO_DIGIT_CENTURY_START = 1970) : 85 -> 1985, 05 -> 2005
    end as dt_pret,
    mt_pret_raw,
    try_to_decimal(replace(regexp_replace(mt_pret_raw, '[^0-9,.-]', ''), ',', '.'), 12, 2) as mt_pret,
    nb_duree_remboursement_raw,
    try_to_number(nb_duree_remboursement_raw) as nb_duree_remboursement,  
    tx_interet_pret_raw,
    try_to_decimal(replace(regexp_replace(tx_interet_pret_raw, '[^0-9,.-]', ''), ',', '.'), 5, 2) as tx_interet_pret,
    cd_type_pret,
    id_emprunteur,
    cd_statut_pret,
    cd_periodicite_remboursement
from source_pret
)

select
    *,
    row_number() over (
        partition by id_pret
        order by dt_pret, mt_pret
    ) as rn
from cleaned_pret