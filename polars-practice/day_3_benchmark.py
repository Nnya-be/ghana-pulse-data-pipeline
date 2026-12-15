# Prediction: polars is faster, by about 5x
import time
import pandas as pd
import polars as pl

PATH = "data/benchmark.parquet"

def run_polars():
    # read the file, group by city_slug, mean of temperature_2m_max
    df = pl.read_parquet(PATH)
    return df.group_by("city_slug").agg(pl.col("temperature_2m_max").mean())

def run_pandas():
    # same job with pandas
    df = pd.read_parquet(PATH)
    return df.groupby("city_slug").agg({"temperature_2m_max": "mean"})

def time_it(func):
    times = []
    for _ in range(3):
        start = time.perf_counter()
        func()
        times.append(time.perf_counter() - start)
    return times

print("polars", time_it(run_polars))
print("pandas", time_it(run_pandas))