-- Remboursements rejetés en SILVER : prêt inconnu ou rejeté, date hors calendrier, mode inconnu.
select
    id_remboursement,
    dt_remboursement,
    id_pret,
    cd_mode_remboursement,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    rejected_reason
from {{ ref('_fact_remboursement_joined') }}
where rejected_reason is not null
