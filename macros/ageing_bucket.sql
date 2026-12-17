{#
    Ageing bucket of a receivable from its days past due: 'not due', then one bucket per bound in
    var invoice_ageing_buckets ([30, 60, 90] gives 1-30, 31-60, 61-90), then '91+'.
#}
{% macro ageing_bucket(days_past_due) -%}
    {%- set bounds = var('invoice_ageing_buckets') -%}
    case
        when {{ days_past_due }} = 0 then 'not due'
        {%- for upper in bounds %}
        {%- set lower = 1 if loop.first else bounds[loop.index0 - 1] + 1 %}
        when {{ days_past_due }} <= {{ upper }} then '{{ lower }}-{{ upper }}'
        {%- endfor %}
        else '{{ bounds[-1] + 1 }}+'
    end
{%- endmacro %}
