{{ config(materialized='view') }}
-- Étape intermédiaire (comme _stg_X_deduplicated en staging) : chaque version de l'emprunteur
-- est reliée à ses dimensions, et on calcule ici le motif de rejet.
-- dim_emprunteur garde les lignes sans motif, dim_emprunteur_rejected garde les autres :
-- la règle « ligne valide » n'est écrite qu'une seule fois.
with emprunteur_joined as (
    select
        s.dbt_scd_id,
        s.dbt_valid_from as valid_from,
        s.dbt_valid_to as valid_to,
        case when s.dbt_valid_to is null then 1 else 0 end as is_current_version,
        s.id_emprunteur,
        s.lb_civilite_emprunteur,
        s.lb_nom_emprunteur,
        s.lb_prenom_emprunteur,
        s.dt_naissance_emprunteur,
        s.lb_email_emprunteur,
        s.cd_postal_emprunteur,
        s.cd_type_emprunteur,
        s.cd_statut_emprunteur,
        cp.id_dim_code_postal,
        te.id_dim_type_emprunteur,
        se.id_dim_statut_emprunteur
    from {{ ref('snap_emprunteur') }} s
        left outer join {{ ref('dim_code_postal') }} cp on cp.cd_postal = s.cd_postal_emprunteur
        left outer join {{ ref('dim_type_emprunteur') }} te on te.cd_type_emprunteur = s.cd_type_emprunteur
        left outer join {{ ref('dim_statut_emprunteur') }} se on se.cd_statut_emprunteur = s.cd_statut_emprunteur
)
select *,
    case
        -- Le code postal est facultatif (règle du staging) : on ne rejette que s'il est rempli ET inconnu.
        when cd_postal_emprunteur is not null and id_dim_code_postal is null then 'unknown postal code'
        when id_dim_type_emprunteur is null   then 'unknown borrower type'
        when id_dim_statut_emprunteur is null then 'unknown borrower status'
    end as rejected_reason
from emprunteur_joined
