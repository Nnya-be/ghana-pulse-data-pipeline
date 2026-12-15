{{
    config(
        materialized ='incremental',
        unique_key = ['date_key', 'base_currency_key', 'quote_currency_key'] ,
        on_schema_change = 'fail'
    )
}}

with date_range as (
    select base_currency, 
    quote_currency,
    min(rate_date) as start_date,
    max(rate_date) as end_date
    from {{ ref('stg_fx') }} 
    {% if is_incremental() %}
    where rate_date >= (select max(source_rate_date) from {{ this }}) - 10
    {% endif %}
    group by base_currency, quote_currency
),
spine as (
    select  base_currency, 
    quote_currency,
    dd.full_date
    from date_range
    cross join {{ ref('dim_date') }} as dd 
    where dd.full_date between start_date and end_date
),
calendar as (
    select spine.base_currency, spine.quote_currency,
    spine.full_date,
    sf.rate,
    sf.rate_date
    from spine
    left join {{ ref('stg_fx') }} as sf
    on spine.full_date = sf.rate_date and spine.base_currency = sf.base_currency
    and spine.quote_currency = sf.quote_currency
),
grouped_dates as (
    select base_currency, quote_currency,
    full_date, rate, rate_date,
    count(rate) over(partition by base_currency, quote_currency order by full_date) as grp
    from calendar
),
filled as (
    select 
        full_date,
        cast(to_char(full_date, 'YYYYMMDD') as integer) as date_key,
        dc.currency_key as base_currency_key,
        dcc.currency_key as quote_currency_key,
        max(rate) over(partition by base_currency, quote_currency, grp) as rate,
        min(rate_date ) over(partition by base_currency, quote_currency, grp) as source_rate_date,
        rate is null as is_carried_forward
        from grouped_dates
        join {{ ref('dim_currency') }} as dc 
        on dc.currency_code = base_currency
        join {{ ref('dim_currency') }} as dcc 
        on dcc.currency_code = quote_currency
)
select date_key, 
base_currency_key, 
quote_currency_key, 
cast(rate as numeric(18, 6)) as rate, 
source_rate_date, 
is_carried_forward 
from filled
{% if is_incremental() %}
where full_date >= (select max(source_rate_date) from {{ this }})
{% endif %}