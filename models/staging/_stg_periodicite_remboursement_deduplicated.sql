with cleaned_periodicite_remboursement as
(
select nullif(trim(cd_periodicite_remboursement),'') as cd_periodicite_remboursement,
       nullif(trim(regexp_replace(initcap(lb_periodicite_remboursement), '\\s+', ' ')),'') as lb_periodicite_remboursement
from {{ source('bronze', 'periodicite_remboursement') }}
)
select *,
    row_number() over (
        partition by cd_periodicite_remboursement
        order by lb_periodicite_remboursement
    ) as rn
    
from cleaned_periodicite_remboursement