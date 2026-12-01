{#
    Macros utilitaires de la modélisation silver / gold.
#}

{# Clé du membre "Inconnu" ajouté à chaque dimension : une FK non résolue pointe dessus au lieu d'être NULL. #}
{% macro unknown_key() -%}
    '-1'
{%- endmacro %}


{# Date de référence des calculs (encours, âge). Vaut current_date() par défaut, ou une date 'YYYY-MM-DD' passée en var. #}
{% macro date_reference() -%}
    {%- set v = var('date_reference', 'current_date()') -%}
    {%- if v | lower in ['current_date()', 'current_date'] -%}
        current_date()
    {%- else -%}
        to_date('{{ v }}', 'YYYY-MM-DD')
    {%- endif -%}
{%- endmacro %}


{# Clé entière YYYYMMDD de dim_date à partir d'une expression date. #}
{% macro date_key(date_expr) -%}
    to_number(to_char({{ date_expr }}, 'YYYYMMDD'))
{%- endmacro %}


{# Dimension de référence simple (code / libellé) : clé de substitution stable + membre "Inconnu". #}
{% macro ref_dimension(staging_model, code_col, label_col, dim_key) -%}
select
    {{ dbt_utils.generate_surrogate_key([code_col]) }} as {{ dim_key }},
    {{ code_col }},
    {{ label_col }}
from {{ ref(staging_model) }}

union all

select
    {{ unknown_key() }} as {{ dim_key }},
    {{ unknown_key() }} as {{ code_col }},
    'Inconnu'           as {{ label_col }}
{%- endmacro %}
