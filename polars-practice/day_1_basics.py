import polars as pl

df = pl.read_csv(source="data/flat/weather_daily.csv", try_parse_dates=True)

print(df.schema)
print(df.height)

results = (
    df.group_by("city_slug")
    .agg(pl.col("temperature_2m_max")
    .mean().alias("average_temp_max"))
    .sort("average_temp_max", descending=True)
    .head(3))

temp_result = df.with_columns(
    pl.col("temperature_2m_max")
    .mean()
    .over("city_slug")
    .alias("city_avg_max")
)

print(results)
print(temp_result.shape)