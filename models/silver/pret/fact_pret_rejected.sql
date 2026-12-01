-- Prêts rejetés en SILVER : une dimension n'a pas été trouvée (règle R7).
select
    id_pret,
    dt_pret,
    id_emprunteur,
    cd_type_pret,
    cd_statut_pret,
    cd_periodicite_remboursement,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    rejected_reason
from {{ ref('_fact_pret_joined') }}
where rejected_reason is not null
