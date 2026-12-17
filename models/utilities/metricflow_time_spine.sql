{#
    One row per day from 2020-01-01 to 2035-12-31: the time spine MetricFlow joins metrics to, and
    the calendar the FX rates are filled forward on. row_number, not seq4 alone: seq4 can skip.
#}
with days as (

    select
        dateadd(
            day,
            row_number() over (order by seq4()) - 1,
            to_date('2020-01-01')
        ) as date_day
    from table(generator(rowcount => 5844))

)

select cast(date_day as date) as date_day
from days
