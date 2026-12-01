{{ config(alias='dim_mode_remboursement') }}
-- Référentiel recopié du SILVER (rien à aplatir).
select
    id_dim_mode_remboursement,
    cd_mode_remboursement,
    lb_mode_remboursement
from {{ ref('dim_mode_remboursement') }}
