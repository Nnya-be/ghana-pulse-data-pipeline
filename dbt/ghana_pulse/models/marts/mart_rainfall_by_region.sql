with city_month as (
	select 
	sum(fcw.rainfall_mm ) as total_rainfall_mm,
	count(*) filter (where fcw.rainfall_mm >= 1) as rainy_days,
	dc.region , dc.city_name ,  dd.calendar_year , 
	dd.month_number , dd.month_name 
	from {{ ref('fact_daily_weather') }} as fcw
	join {{ ref('dim_city') }} as dc 
	on dc.city_key  = fcw.city_key
		join {{ ref('dim_date') }} as dd 
		on dd.date_key = fcw.date_key 
	group by dc.region, dc.city_name, dd.calendar_year, dd.month_number, dd.month_name
), 
region_month as (
    select 
    region, month_number,
    month_name, calendar_year,
    round(avg(total_rainfall_mm)::numeric, 1) as avg_city_rainfall_mm,
    round(avg(rainy_days)::numeric, 1) as avg_city_rainy_days
from city_month
group by region, calendar_year, month_number, month_name
)
select * from region_month

