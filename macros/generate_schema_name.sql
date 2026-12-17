{#
    Custom schemas as they are in production (FINANCE, OPERATIONS, ...); in every other target the
    custom schema is a suffix of the developer's or the job's schema (DBT_JDOE_FINANCE), so dev and
    CI builds never write to the production schemas.
#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- set default_schema = target.schema -%}
    {%- if custom_schema_name is none -%}
        {{ default_schema }}
    {%- elif target.name == 'prod' -%}
        {{ custom_schema_name | trim }}
    {%- else -%}
        {{ default_schema }}_{{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
