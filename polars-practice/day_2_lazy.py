import polars as pl

lf = pl.scan_csv("data/flat/weather_daily.csv", try_parse_dates=True)

print(lf.collect_schema())


results = (
    lf.group_by("city_slug")
    .agg(pl.col("temperature_2m_max")
    .mean().alias("average_temp_max"))
    .sort("average_temp_max", descending=True)
    .head(3))

temp_result = lf.with_columns(
    pl.col("temperature_2m_max")
    .mean()
    .over("city_slug")
    .alias("city_avg_max")
)

print(results.collect())
print(temp_result.collect().shape)

print(results.explain(optimized=True))