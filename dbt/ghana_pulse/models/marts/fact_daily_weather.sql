{{ config(
    materialized = 'incremental',
    unique_key = ['city_key', 'date_key'],
    on_schema_change = 'fail'
)
}}

select 
    c.city_key,
    cast(to_char(w.weather_date, 'YYYYMMDD') as integer) as date_key,
    w.temp_max_c,
    w.temp_min_c,
    w.rainfall_mm
from {{ ref('stg_weather') }} as w
join {{ ref('dim_city') }} as c
    on w.city_slug = c.city_slug

{% if is_incremental() %}
where cast(to_char(w.weather_date, 'YYYYMMDD') as integer) >= (select max(date_key) from {{ this }})
{% endif %}