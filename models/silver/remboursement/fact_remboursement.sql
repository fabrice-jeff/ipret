-- Fait « remboursement » : une ligne par remboursement, reliée directement à toutes les dimensions du prêt
-- et à son mode de remboursement. Aucune clé étrangère vers fact_pret.
select
    id_remboursement,
    id_pret,
    id_dim_calendar_remboursement,
    id_dim_calendar_pret,
    id_dim_emprunteur,
    id_dim_type_pret,
    id_dim_statut_pret,
    id_dim_periodicite_remboursement,
    id_dim_mode_remboursement,
    mt_rembourse,
    mt_capital_paye,
    mt_interet_paye,
    1 as nb_remboursement
from {{ ref('_fact_remboursement_joined') }}
where rejected_reason is null
