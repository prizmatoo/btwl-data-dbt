{#
    One rate to the reporting currency per currency and day. Ledgerline publishes on business days
    only, so each day takes the latest rate published on or before it. The reporting currency
    itself gets a rate of 1 for every day.
#}
with rates as (

    select
        rate_date,
        from_currency as currency,
        rate as rate_to_reporting
    from {{ ref('stg_ledgerline__fx_rates') }}
    where to_currency = '{{ var("reporting_currency") }}'

),

days as (

    select date_day
    from {{ ref('metricflow_time_spine') }}
    where date_day between (select min(rate_date) from rates) and current_date

),

currencies as (

    select distinct currency
    from rates
    where currency != '{{ var("reporting_currency") }}'

),

calendar as (

    select
        days.date_day as rate_date,
        currencies.currency,
        rates.rate_to_reporting
    from days
    cross join currencies
    left join rates
        on
            currencies.currency = rates.currency
            and days.date_day = rates.rate_date

),

filled as (

    select
        rate_date,
        currency,
        last_value(rate_to_reporting ignore nulls) over (
            partition by currency
            order by rate_date
            rows between unbounded preceding and current row
        ) as rate_to_reporting
    from calendar

),

reporting_currency as (

    select
        date_day as rate_date,
        '{{ var("reporting_currency") }}' as currency,
        cast(1 as number(18, 8)) as rate_to_reporting
    from days

)

select * from filled
where rate_to_reporting is not null

union all

select * from reporting_currency
