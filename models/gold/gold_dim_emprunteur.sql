{{ config(alias='dim_emprunteur') }}
-- Étoile : l'emprunteur porte directement son type, son statut et sa géographie (code postal > département > région).
-- Une ligne par version SCD2, comme dans le SILVER.
-- Écart avec le prof : il fait un INNER JOIN sur la géographie, qui supprimerait les 3 857 emprunteurs
-- sans code postal (et rendrait leurs prêts orphelins). On fait un LEFT JOIN : leur géographie reste vide.
with geographic_area as (
    select
        cp.id_dim_code_postal,
        cp.cd_postal,
        d.cd_department,
        d.lb_department,
        r.cd_region,
        r.lb_region
    from {{ ref('dim_code_postal') }} cp
        inner join {{ ref('dim_department') }} d on d.id_dim_department = cp.id_dim_department
        inner join {{ ref('dim_region') }} r on r.id_dim_region = d.id_dim_region
)
select
    e.id_dim_emprunteur,
    e.valid_from,
    e.valid_to,
    e.is_current_version,
    e.id_emprunteur,
    e.lb_civilite_emprunteur,
    e.lb_nom_emprunteur,
    e.lb_prenom_emprunteur,
    e.dt_naissance_emprunteur,
    e.lb_email_emprunteur,
    te.cd_type_emprunteur,
    te.lb_type_emprunteur,
    se.cd_statut_emprunteur,
    se.lb_statut_emprunteur,
    ga.cd_postal,
    ga.cd_department,
    ga.lb_department,
    ga.cd_region,
    ga.lb_region
from {{ ref('dim_emprunteur') }} e
    inner join {{ ref('dim_type_emprunteur') }} te on te.id_dim_type_emprunteur = e.id_dim_type_emprunteur
    inner join {{ ref('dim_statut_emprunteur') }} se on se.id_dim_statut_emprunteur = e.id_dim_statut_emprunteur
    left outer join geographic_area ga on ga.id_dim_code_postal = e.id_dim_code_postal
