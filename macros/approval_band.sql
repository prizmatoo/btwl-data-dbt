{#
    Approval band of a requisition from its amount in the reporting currency. The bounds are the
    project vars approval_band_t2_from and approval_band_t3_from (dbt_project.yml), the thresholds
    btwl-approval-router routes procurement-t1, -t2 and -t3 on.
#}
{% macro approval_band(amount) -%}
    case
        when {{ amount }} >= {{ var('approval_band_t3_from') }} then 'T3'
        when {{ amount }} >= {{ var('approval_band_t2_from') }} then 'T2'
        else 'T1'
    end
{%- endmacro %}
