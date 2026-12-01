{# Échoue si la relation testée ne contient aucune ligne (chargement amont raté ou table vidée). #}
{% test not_empty(model) %}
select 'table vide' as erreur
where (select count(*) from {{ model }}) = 0
{% endtest %}
