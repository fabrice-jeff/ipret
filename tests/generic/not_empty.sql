{% test not_empty(model) %}
-- Échoue si la relation ne contient aucune ligne
select 1 as empty_relation
where not exists (select 1 from {{ model }})
{% endtest %}
