{{ config(materialized='view') }}
-- Étape intermédiaire du remboursement.
-- Règle du cours : pas de lien entre deux tables de faits. fact_remboursement ne pointe donc pas vers fact_pret :
-- il reprend directement les clés de dimension du prêt (date du prêt, emprunteur, type, statut, périodicité),
-- lues dans la vue _fact_pret_joined. id_pret reste une simple colonne (pour retrouver les remboursements d'un prêt).
with remboursement_joined as (
    select
        r.id_remboursement,
        r.dt_remboursement,
        r.id_pret,
        r.cd_mode_remboursement,
        cr.id_dim_calendar as id_dim_calendar_remboursement,
        p.id_dim_calendar as id_dim_calendar_pret,
        p.id_dim_emprunteur,
        p.id_dim_type_pret,
        p.id_dim_statut_pret,
        p.id_dim_periodicite_remboursement,
        m.id_dim_mode_remboursement,
        r.mt_rembourse,
        r.mt_capital_paye,
        r.mt_interet_paye
    from {{ ref('stg_remboursement') }} r
        -- Seulement les prêts valides : un remboursement d'un prêt rejeté est rejeté lui aussi.
        left outer join {{ ref('_fact_pret_joined') }} p
            on p.id_pret = r.id_pret
            and p.rejected_reason is null
        left outer join {{ ref('dim_calendar') }} cr on cr.dt_calendar = r.dt_remboursement
        left outer join {{ ref('dim_mode_remboursement') }} m on m.cd_mode_remboursement = r.cd_mode_remboursement
)
select *,
    case
        when id_dim_calendar_pret is null      then 'unknown or rejected loan'
        when id_dim_calendar_remboursement is null then 'missing period'
        when id_dim_mode_remboursement is null then 'unknown repayment method'
    end as rejected_reason
from remboursement_joined
