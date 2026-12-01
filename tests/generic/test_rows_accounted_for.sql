{#
    Réconciliation staging : chaque ligne du modèle dédoublonné doit se retrouver
    dans EXACTEMENT UNE des deux sorties :
      - le modèle stg_* (lignes valides, rn = 1), repérée par sa clé naturelle ;
      - la table de rejets, repérée par rejection_id (même hash que dans le modèle de rejet).
    Renvoie les lignes perdues (0 sortie) ou dupliquées (2 sorties).

    Paramètres :
      valid_model      : ref du modèle stg_* valide
      rejected_model   : ref de la table de rejets
      natural_key      : liste des colonnes de clé naturelle
      rejection_columns: liste des colonnes hachées pour rejection_id (identique au modèle de rejet)
#}
{% test rows_accounted_for(model, valid_model, rejected_model, natural_key, rejection_columns) %}

with source_rows as (
    select
        d.*,
        {{ dbt_utils.generate_surrogate_key(rejection_columns) }} as expected_rejection_id
    from {{ model }} d
),

checked as (
    select
        s.*,
        iff(s.rn = 1 and exists (
            select 1 from {{ valid_model }} v
            where {% for col in natural_key %}v.{{ col }} = s.{{ col }}{% if not loop.last %} and {% endif %}{% endfor %}
        ), 1, 0) as in_valid,
        iff(exists (
            select 1 from {{ rejected_model }} r
            where r.rejection_id = s.expected_rejection_id
        ), 1, 0) as in_rejected
    from source_rows s
)

select *
from checked
where in_valid + in_rejected <> 1

{% endtest %}
