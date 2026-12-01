{{ config(alias='dim_periodicite_remboursement') }}
-- Référentiel recopié du SILVER (rien à aplatir).
select
    id_dim_periodicite_remboursement,
    cd_periodicite_remboursement,
    lb_periodicite_remboursement
from {{ ref('dim_periodicite_remboursement') }}
