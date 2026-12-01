{{ config(materialized='view') }}
-- Étape intermédiaire : chaque prêt est relié à ses dimensions, puis on calcule le motif de rejet.
-- fact_pret et fact_pret_rejected lisent cette vue. fact_remboursement aussi : il reprend les dimensions
-- du prêt ici, sans lien vers la table fact_pret (règle du cours : pas de lien entre deux faits).
with pret_joined as (
    select
        p.id_pret,
        p.dt_pret,
        p.id_emprunteur,
        p.cd_type_pret,
        p.cd_statut_pret,
        p.cd_periodicite_remboursement,
        c.id_dim_calendar,
        e.id_dim_emprunteur,
        tp.id_dim_type_pret,
        sp.id_dim_statut_pret,
        pr.id_dim_periodicite_remboursement,
        p.mt_pret,
        p.nb_duree_remboursement,
        p.tx_interet_pret
    from {{ ref('stg_pret') }} p
        left outer join {{ ref('dim_calendar') }} c on c.dt_calendar = p.dt_pret
        -- SCD2 : on cherche la version de l'emprunteur valable à la date du prêt.
        -- Les versions encore valables à cette date sont celles qui se terminent après (ou jamais).
        -- On garde la plus ANCIENNE d'entre elles (qualify plus bas).
        -- Si le prêt est antérieur au premier snapshot, c'est la première version qui est prise.
        left outer join {{ ref('dim_emprunteur') }} e
            on e.id_emprunteur = p.id_emprunteur
            and (p.dt_pret < e.valid_to or e.valid_to is null)
        left outer join {{ ref('dim_type_pret') }} tp on tp.cd_type_pret = p.cd_type_pret
        left outer join {{ ref('dim_statut_pret') }} sp on sp.cd_statut_pret = p.cd_statut_pret
        left outer join {{ ref('dim_periodicite_remboursement') }} pr
            on pr.cd_periodicite_remboursement = p.cd_periodicite_remboursement
    -- Écart avec le projet du prof : il trie par valid_from DESC, ce qui prend toujours la version
    -- actuelle, même pour une vente faite avant le changement. On trie en ASC.
    qualify row_number() over (partition by p.id_pret order by e.valid_from) = 1
)
select *,
    case
        when id_dim_calendar is null                  then 'missing period'
        when id_dim_emprunteur is null                then 'unknown borrower'
        when id_dim_type_pret is null                 then 'unknown loan type'
        when id_dim_statut_pret is null               then 'unknown loan status'
        when id_dim_periodicite_remboursement is null then 'unknown repayment frequency'
    end as rejected_reason
from pret_joined
