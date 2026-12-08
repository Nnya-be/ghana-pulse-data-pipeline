with daily as (
    select
        bc.currency_code as base_currency,
        qc.currency_code as quote_currency,
        dd.calendar_year,
        dd.month_number,
        dd.month_name,
        dd.full_date,
        f.rate,
        f.is_carried_forward,
        row_number() over (
            partition by bc.currency_code, qc.currency_code, dd.calendar_year, dd.month_number
            order by dd.full_date desc
        ) as rn
    from {{ ref('fact_fx_rate') }} as f
    join {{ ref('dim_date') }} as dd on dd.date_key = f.date_key
    join {{ ref('dim_currency') }} as bc on bc.currency_key = f.base_currency_key
    join {{ ref('dim_currency') }} as qc on qc.currency_key = f.quote_currency_key
),
monthly as (
    select
        base_currency,
        quote_currency,
        calendar_year,
        month_number,
        month_name,
        round(avg(rate)::numeric, 4) as avg_rate,
        max(rate) filter (where rn = 1) as month_end_rate,
        count(*) filter (where is_carried_forward) as carried_days
    from daily
    group by base_currency, quote_currency, calendar_year, month_number, month_name
),
with_change as (
    select
        *,
        round(
            (
                (avg_rate - lag(avg_rate) over (w))
                / lag(avg_rate) over (w)
                * 100
            )::numeric, 2
        ) as pct_change_avg_rate
    from monthly
    window w as (partition by base_currency, quote_currency order by calendar_year, month_number)
)
select * from with_change