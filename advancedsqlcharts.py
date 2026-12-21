from pathlib import Path
import duckdb
import matplotlib.pyplot as plt

out_dir = Path("assets")  # change to "charts" if your earlier plots use that folder
out_dir.mkdir(parents=True, exist_ok=True)

con = duckdb.connect("olist_charts.duckdb", read_only=True)
sql = Path("queries/advanced_analytics.sql").read_text(encoding="utf-8")

clean_sql = "\n".join(
    line for line in sql.splitlines() if not line.strip().startswith("--")
)
queries = [q.strip() for q in clean_sql.split(";") if q.strip()]

# Query 2: RFM segment counts
rfm = con.sql(queries[1]).df()
ax = (
    rfm.set_index("segment")["customers"]
    .sort_values()
    .plot(kind="barh", figsize=(8, 4.2), title="Customers by RFM Segment")
)
ax.set_xlabel("Customers")
ax.set_ylabel("RFM Segment")
fig = ax.get_figure()
fig.tight_layout()
fig.savefig(out_dir / "rfm_segments.png", dpi=200)
plt.close(fig)

# Query 3: Monthly repeat rate (skip tiny tail cohorts)
cohorts = con.sql(queries[2]).df().copy()
cohorts["cohort_label"] = cohorts["cohort_month"].astype(str).str.slice(0, 7)
filtered = cohorts[cohorts["new_customers"] >= 50]

ax = filtered.plot(
    x="cohort_label",
    y="repeat_rate_pct",
    kind="line",
    marker="o",
    figsize=(8.5, 4),
    title="Monthly Repeat Purchase Rate (>= 50 New Customers)",
    legend=False,
)
ax.set_xlabel("Cohort Month")
ax.set_ylabel("Repeat Rate (%)")
ax.grid(axis="y", linestyle="--", alpha=0.4)
fig = ax.get_figure()
fig.tight_layout()
fig.savefig(out_dir / "cohort_repeat_rate.png", dpi=200)
plt.close(fig)

con.close()

