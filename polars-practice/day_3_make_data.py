import numpy as np
import polars as pl

city_list = ["accra", "kumasi", "tamale", "takoradi", "cape-coast", "ho", "bolgatanga", "wa", "sunyani", "techiman", "bolga", "navrongo", "koforidua", "obomeng", "bibiani", "bawku"]
n_rows = 5000000
rng = np.random.default_rng(42)
temperature_list = rng.uniform(25, 38, size=n_rows)
df = pl.DataFrame({
    "city_slug": rng.choice(city_list, size=n_rows),
    "temperature_2m_max": temperature_list
})

df.write_parquet("data/benchmark.parquet")