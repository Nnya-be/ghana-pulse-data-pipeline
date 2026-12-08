with weekly as (
    select
        dc.city_name,
        dc.region,
        date_trunc('week', dd.full_date)::date as week_start,
        avg(f.temp_max_c) as avg_temp_max_c,
        max(f.temp_max_c) as hottest_day_c,
        count(*) as days_in_week,
        count(*) < 7 as is_partial_week
    from {{ ref('fact_daily_weather') }} as f
    join {{ ref('dim_city') }} as dc on dc.city_key = f.city_key
    join {{ ref('dim_date') }} as dd on dd.date_key = f.date_key
    group by dc.city_name, dc.region, date_trunc('week', dd.full_date)::date
),
ranked as (
    select
        *,
        rank() over (
            partition by city_name
            order by avg_temp_max_c desc, hottest_day_c desc
        ) as heat_rank
    from weekly
)
select
    city_name,
    region,
    week_start,
    heat_rank,
    round(avg_temp_max_c::numeric, 1) as avg_temp_max_c,
    hottest_day_c,
    days_in_week,
    is_partial_week
from ranked
where heat_rank <= 5