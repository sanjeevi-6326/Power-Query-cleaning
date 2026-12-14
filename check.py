"""Repeat the same cleaning rules in pandas, to check the Power Query result."""
import csv, glob, re
import pandas as pd
rows = []
for f in sorted(glob.glob("raw/*.csv")):
    data = list(csv.reader(open(f, encoding="utf-8")))
    start = next(i for i, r in enumerate(data) if "order" in r[0].lower())
    rows += [r for r in data[start+1:] if r[0].strip()]
df = pd.DataFrame(rows, columns=["OrderID","Date","Region","Product","Amount"])
df["Date"] = [pd.to_datetime(d, format="%Y-%m-%d" if d[4] == "-" else ("%d/%m/%Y" if "/" in d else "%d-%b-%Y")).date() for d in df.Date]
df["Region"] = df.Region.str.strip().str.title().replace("", "Unknown")
df["Product"] = df["Product"].str.strip().str.title()
df["Amount"] = pd.to_numeric([re.sub(r"[^0-9.]", "", a) for a in df.Amount])
df = df.dropna(subset=["Amount"]).drop_duplicates("OrderID").sort_values("Date")
df.to_csv("expected_clean.csv", index=False)
print(len(df), "rows, total", int(df.Amount.sum()))
