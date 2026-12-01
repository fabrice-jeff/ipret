-- List rejected remboursement
{{config(
    materialized='incremental',
    unique_key='rejection_id'
)}}
select
    {{ dbt_utils.generate_surrogate_key(['id_remboursement', 'dt_remboursement_raw', 'mt_rembourse_raw', 'mt_capital_paye_raw', 'mt_interet_paye_raw', 'cd_mode_remboursement', 'id_pret', 'rn']) }} as rejection_id,
    id_remboursement,
    dt_remboursement_raw, dt_remboursement,
    mt_rembourse_raw, mt_rembourse,
    mt_capital_paye_raw, mt_capital_paye,
    mt_interet_paye_raw, mt_interet_paye,
    cd_mode_remboursement, id_pret,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when id_remboursement is null       then 'missing repayment id'
        when dt_remboursement_raw is null   then 'missing repayment date'
        when dt_remboursement is null       then 'invalid repayment date'
        when mt_rembourse_raw is null       then 'missing repaid amount'
        when mt_rembourse is null           then 'invalid repaid amount'
        when mt_capital_paye_raw is null    then 'missing capital paid'
        when mt_capital_paye is null        then 'invalid capital paid'
        when mt_interet_paye_raw is null    then 'missing interest paid'
        when mt_interet_paye is null        then 'invalid interest paid'
        when cd_mode_remboursement is null  then 'missing repayment method code'
        when id_pret is null                then 'missing loan id'
        when rn > 1                         then 'duplicate key'
    end as rejected_reason
from {{ ref('_stg_remboursement_deduplicated') }}
where rn > 1
    or id_remboursement is null
    or dt_remboursement is null
    or mt_rembourse is null
    or mt_capital_paye is null
    or mt_interet_paye is null
    or cd_mode_remboursement is null
    or id_pret is null