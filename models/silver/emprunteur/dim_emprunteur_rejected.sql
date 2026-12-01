-- Versions d'emprunteur rejetées : code inconnu dans une dimension (règle R7).
-- Table recalculée à chaque run (comme chez le prof) : pas d'anciens rejets qui traînent.
select
    dbt_scd_id,
    id_emprunteur,
    lb_nom_emprunteur,
    lb_prenom_emprunteur,
    cd_postal_emprunteur,
    cd_type_emprunteur,
    cd_statut_emprunteur,
    valid_from,
    valid_to,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    rejected_reason
from {{ ref('_dim_emprunteur_joined') }}
where rejected_reason is not null
