{{ config(alias='fact_pret') }}
-- Fait recopié du SILVER, comme gold_factSale chez le prof. Les clés pointent vers les dimensions GOLD.
select
    id_pret,
    id_dim_calendar,
    id_dim_emprunteur,
    id_dim_type_pret,
    id_dim_statut_pret,
    id_dim_periodicite_remboursement,
    mt_pret,
    nb_duree_remboursement,
    tx_interet_pret,
    nb_pret
from {{ ref('fact_pret') }}
