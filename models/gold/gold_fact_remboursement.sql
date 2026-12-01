{{ config(alias='fact_remboursement') }}
-- Fait recopié du SILVER. Toujours aucun lien vers fact_pret : il porte directement les dimensions du prêt.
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
    nb_remboursement
from {{ ref('fact_remboursement') }}
