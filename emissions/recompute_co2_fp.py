import pandas as pd
import os

UK_CI = 170.0

path      = os.path.join(os.path.dirname(__file__), "energy_breakdown.csv")
em_path   = os.path.join(os.path.dirname(__file__), "emissions.csv")

df = pd.read_csv(path)
em = pd.read_csv(em_path)

kwh_cols = [c for c in df.columns if c.endswith("_kwh")]
for kwh_col in kwh_cols:
    co2_col = kwh_col.replace("_kwh", "_co2_g")
    if co2_col in df.columns:
        df[co2_col] = (df[kwh_col] * UK_CI).round(6)

pipeline = em[em["project_name"] == "pytlm_full_pipeline"]["energy_consumed"].reset_index(drop=True)

if len(pipeline) == len(df):
    df["overall_kwh"]   = pipeline.round(6).values
    df["overall_co2_g"] = (df["overall_kwh"] * UK_CI).round(6)
else:
    print(f"WARNING: pipeline rows ({len(pipeline)}) != energy_breakdown rows ({len(df)}) — falling back to sum")
    df["overall_kwh"]   = (df["preprocess_kwh"] + df["test_gen_kwh"] + df["error_repair_kwh"]).round(6)
    df["overall_co2_g"] = (df["overall_kwh"] * UK_CI).round(6)

out_path = os.path.join(os.path.dirname(__file__), "energy_breakdown_corrected.csv")
df.to_csv(out_path, index=False)
print(f"Written: {out_path}")
print(df.to_string(index=False))