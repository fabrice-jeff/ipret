with source_emprunteur as
(
select
    case when upper(trim(id_emprunteur))           in ('', '-', 'N/A', 'NULL') then null else trim(id_emprunteur)           end as id_emprunteur,
    case when upper(trim(lb_civilite_emprunteur))  in ('', '-', 'N/A', 'NULL') then null else trim(lb_civilite_emprunteur)  end as lb_civilite_emprunteur,
    case when upper(trim(lb_nom_emprunteur))       in ('', '-', 'N/A', 'NULL') then null else trim(lb_nom_emprunteur)       end as lb_nom_emprunteur,
    case when upper(trim(lb_prenom_emprunteur))    in ('', '-', 'N/A', 'NULL') then null else trim(lb_prenom_emprunteur)    end as lb_prenom_emprunteur,
    case when upper(trim(dt_naissance_emprunteur)) in ('', '-', 'N/A', 'NULL') then null else trim(dt_naissance_emprunteur) end as dt_naissance_emprunteur_raw,
    case when upper(trim(lb_email_emprunteur))     in ('', '-', 'N/A', 'NULL') then null else trim(lb_email_emprunteur)     end as lb_email_emprunteur,
    case when upper(trim(cd_postal_emprunteur))    in ('', '-', 'N/A', 'NULL') then null else trim(cd_postal_emprunteur)    end as cd_postal_emprunteur,
    case when upper(trim(cd_type_emprunteur))      in ('', '-', 'N/A', 'NULL') then null else trim(cd_type_emprunteur)      end as cd_type_emprunteur,
    case when upper(trim(cd_statut_emprunteur))    in ('', '-', 'N/A', 'NULL') then null else trim(cd_statut_emprunteur)    end as cd_statut_emprunteur
from {{ source('bronze', 'emprunteur')}}
),
cleaned_emprunteur as
(
select
    id_emprunteur,
    lb_civilite_emprunteur,
    regexp_replace(initcap(lb_nom_emprunteur), '\\s+', ' ')    as lb_nom_emprunteur,
    regexp_replace(initcap(lb_prenom_emprunteur), '\\s+', ' ') as lb_prenom_emprunteur,
    dt_naissance_emprunteur_raw,
    case
        when regexp_like(dt_naissance_emprunteur_raw, '[0-9]{2}/[0-9]{2}/[0-9]{4}')   then try_to_date(dt_naissance_emprunteur_raw, 'DD/MM/YYYY')
        when regexp_like(dt_naissance_emprunteur_raw, '[0-9]{4}-[0-9]{2}-[0-9]{2}')   then try_to_date(dt_naissance_emprunteur_raw, 'YYYY-MM-DD')
        when regexp_like(dt_naissance_emprunteur_raw, '[0-9]{2}-[0-9]{2}-[0-9]{4}')   then try_to_date(dt_naissance_emprunteur_raw, 'DD-MM-YYYY')
        when regexp_like(dt_naissance_emprunteur_raw, '[0-9]{2}[.][0-9]{2}[.][0-9]{4}') then try_to_date(dt_naissance_emprunteur_raw, 'DD.MM.YYYY')
        when regexp_like(dt_naissance_emprunteur_raw, '[0-9]{2}/[0-9]{2}/[0-9]{2}')   then try_to_date(dt_naissance_emprunteur_raw, 'DD/MM/YY')  -- siècle déduit par Snowflake (TWO_DIGIT_CENTURY_START = 1970) : 85 -> 1985, 05 -> 2005
    end as dt_naissance_emprunteur,
    lb_email_emprunteur,
    cd_postal_emprunteur,
    cd_type_emprunteur,
    cd_statut_emprunteur
from source_emprunteur
)

select
    *,
    row_number() over (
        partition by id_emprunteur
        order by lb_nom_emprunteur, lb_prenom_emprunteur
    ) as rn
from cleaned_emprunteur