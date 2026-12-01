-- Niveau le plus fin : une ligne par jour. Clé AAAAMMJJ comme dans le projet du prof (20260801).
-- On génère un peu trop de jours (366 par an) : la jointure avec dim_mois retire ceux qui dépassent la dernière année.
with generate_date as (
    select dateadd(day, row_number() over (order by seq4()) - 1,
                   date_from_parts({{ var('calendar_start_year') }}, 1, 1)) as dt_calendar
    from table(generator(rowcount => {{ 366 * (var('calendar_end_year') - var('calendar_start_year') + 1) }}))
)
select
    to_number(to_char(d.dt_calendar, 'YYYYMMDD')) as id_dim_calendar,
    d.dt_calendar,
    day(d.dt_calendar) as num_jour,
    -- dayofweekiso : 1 = lundi ... 7 = dimanche, quel que soit le paramètre WEEK_START de la session
    decode(dayofweekiso(d.dt_calendar),
        1, 'Lundi', 2, 'Mardi', 3, 'Mercredi', 4, 'Jeudi', 5, 'Vendredi', 6, 'Samedi', 7, 'Dimanche'
    ) as lb_jour_semaine,
    m.id_dim_mois
from generate_date d
    inner join {{ ref('dim_mois') }} m
        on m.id_dim_mois = year(d.dt_calendar) * 100 + month(d.dt_calendar)
