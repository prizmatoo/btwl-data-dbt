{#
    Amounts land in minor units (cents), as @btwl/pricing keeps money. Every BTWL currency has two
    decimals (EUR, GBP, USD, SEK, NOK, DKK), so minor to major is a division by 100.
#}
{% macro minor_to_major(column_name) -%}
    cast({{ column_name }} / 100.0 as number(18, 2))
{%- endmacro %}

{#
    Converts an amount to the reporting currency with the day's Ledgerline rate. `fx_alias` is the
    alias of int_fx_rates__daily joined on the amount's currency and day.
#}
{% macro to_reporting_currency(amount, fx_alias='fx') -%}
    cast({{ amount }} * {{ fx_alias }}.rate_to_reporting as number(18, 2))
{%- endmacro %}
