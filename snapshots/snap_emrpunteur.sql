{% snapshot snap_emprunteur %}
{{
    config(
        target_schema='silver',
        unique_key='id_emprunteur',
        strategy='check',
        check_cols=[
            'lb_civilite_emprunteur',
            'lb_nom_emprunteur',
            'lb_prenom_emprunteur',
            'dt_naissance_emprunteur',
            'lb_email_emprunteur',
            'cd_postal_emprunteur',
            'cd_type_emprunteur',
            'cd_statut_emprunteur'
        ],
    )
}}

select
    id_emprunteur,
    lb_civilite_emprunteur,
    lb_nom_emprunteur,
    lb_prenom_emprunteur,
    try_to_date(trim(DT_NAISSANCE_EMPRUNTEUR), 'DD/MM/YYYY') as DT_NAISSANCE_EMPRUNTEUR,
    lb_email_emprunteur,
    cd_postal_emprunteur,
    cd_type_emprunteur,
    cd_statut_emprunteur
from {{ source('bronze', 'emprunteur') }}
{% endsnapshot %}
