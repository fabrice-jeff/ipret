{{ config(alias='dim_type_pret') }}
-- Référentiel recopié du SILVER (rien à aplatir).
select
    id_dim_type_pret,
    cd_type_pret,
    lb_type_pret
from {{ ref('dim_type_pret') }}
