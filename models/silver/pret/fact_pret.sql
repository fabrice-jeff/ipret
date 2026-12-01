-- Fait « prêt » : une ligne par prêt, reliée à 5 dimensions.
-- Écart avec le projet du prof : son fact_sale garde les lignes où une clé est NULL (filtre inversé).
-- Ici on garde les prêts SANS motif de rejet.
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
    1 as nb_pret
from {{ ref('_fact_pret_joined') }}
where rejected_reason is null
