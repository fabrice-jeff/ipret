-- Une ligne par VERSION d'emprunteur (SCD2). La clé métier id_emprunteur peut donc apparaître plusieurs fois,
-- une seule de ses lignes a is_current_version = 1.
select
    row_number() over (order by id_emprunteur, valid_from) as id_dim_emprunteur,
    id_emprunteur,
    lb_civilite_emprunteur,
    lb_nom_emprunteur,
    lb_prenom_emprunteur,
    dt_naissance_emprunteur,
    lb_email_emprunteur,
    id_dim_code_postal,
    id_dim_type_emprunteur,
    id_dim_statut_emprunteur,
    valid_from,
    valid_to,
    is_current_version
from {{ ref('_dim_emprunteur_joined') }}
where rejected_reason is null
