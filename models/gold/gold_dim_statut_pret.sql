{{ config(alias='dim_statut_pret') }}
-- Référentiel recopié du SILVER (rien à aplatir).
select
    id_dim_statut_pret,
    cd_statut_pret,
    lb_statut_pret
from {{ ref('dim_statut_pret') }}
