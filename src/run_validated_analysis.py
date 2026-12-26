"""Run the validated Olist reporting model against local original CSVs."""
import argparse
import re
import sqlite3
from pathlib import Path
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.dates import DateFormatter, MonthLocator

ROOT = Path(__file__).resolve().parents[1]
FILES = {
    "orders": "olist_orders_dataset.csv",
    "customers": "olist_customers_dataset.csv",
    "payments": "olist_order_payments_dataset.csv",
    "reviews": "olist_order_reviews_dataset.csv",
    "order_items": "olist_order_items_dataset.csv",
    "products": "olist_products_dataset.csv",
    "category_translation": "product_category_name_translation.csv",
}
UNIQUE_KEYS = {
    "orders": ["order_id"],
    "customers": ["customer_id"],
    "products": ["product_id"],
    "order_items": ["order_id", "order_item_id"],
    "payments": ["order_id", "payment_sequential"],
    "category_translation": ["product_category_name"],
}


def analyze(data_dir):
    missing = [f for f in FILES.values() if not (data_dir / f).exists()]
    if missing:
        raise FileNotFoundError("Missing source file(s): " + ", ".join(missing))
    results = {}
    with sqlite3.connect(":memory:") as connection:
        for table, filename in FILES.items():
            data = pd.read_csv(data_dir / filename, low_memory=False)
            if table in UNIQUE_KEYS:
                keys = UNIQUE_KEYS[table]
                if data[keys].isnull().any().any() or data.duplicated(keys).any():
                    raise ValueError(f"Missing or duplicate primary key in {table}: {keys}")
            data.to_sql(table, connection, index=False, if_exists="fail")
        connection.executescript((ROOT / "sql/05_order_level_model.sql").read_text())
        query_text = (ROOT / "sql/06_validated_kpis.sql").read_text()
        queries = re.split(r"^-- name: (\w+)\s*$", query_text, flags=re.M)
        for name, query in zip(queries[1::2], queries[2::2]):
            results[name] = pd.read_sql_query(query, connection)
    audit = results["quality_checks"].iloc[0]
    assert audit.source_orders == audit.order_fact_rows == audit.distinct_order_fact_ids
    assert abs(audit.source_delivered_paid_brl - audit.fact_delivered_paid_brl) < .01
    return results


def dashboard(results, destination):
    kpi = results["kpis"].iloc[0]
    monthly = results["monthly_performance"].assign(
        month=lambda x: pd.to_datetime(x.month)
    ).set_index("month").asfreq("MS")
    category = results["category_performance"].head(5).iloc[::-1]
    reviews = results["delivery_reviews"]
    colors = {"ink": "#183449", "muted": "#506579", "teal": "#087F83", "amber": "#C97022",
              "bg": "#F3F6F9", "line": "#DCE5EA", "blue": "#487E9F"}
    plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 10,
                         "axes.spines.top": False, "axes.spines.right": False,
                         "axes.edgecolor": colors["line"],
                         "axes.labelcolor": colors["muted"],
                         "text.color": colors["ink"], "xtick.color": colors["muted"],
                         "ytick.color": colors["muted"]})
    fig = plt.figure(figsize=(14, 9), facecolor=colors["bg"])
    fig.text(.052,.947,"Olist | E-commerce performance", fontsize=26, weight="bold")
    fig.text(.052,.914,"SALES  /  DELIVERY  /  CUSTOMER EXPERIENCE  ·  2016–2018", fontsize=10, color=colors["muted"], weight="medium")
    fig.text(.948,.927,"VALIDATED ORDER-LEVEL ANALYSIS", ha="right", fontsize=10,color=colors["teal"],weight="bold")
    metrics = [
        ("Delivered orders", f"{int(kpi.delivered_orders):,}", "Order status = delivered"),
        ("Payment value", f"R$ {kpi.delivered_paid_brl/1e6:.2f}M", "Customer payments"),
        ("Avg. order payment", f"R$ {kpi.average_order_payment_brl:.2f}", "Paid delivered orders"),
        ("Late delivery rate", f"{kpi.late_rate_pct:.2f}%", f"{int(kpi.late_orders):,} late orders"),
        ("Avg. review", f"{kpi.average_order_review:.2f}/5", "Reviewed delivered orders"),
    ]
    for i,(label,value,note) in enumerate(metrics):
        ax=fig.add_axes([.052+i*.181,.758,.169,.123],facecolor="white")
        ax.set_xticks([]);ax.set_yticks([])
        for spine in ax.spines.values(): spine.set_visible(False)
        ax.text(.075,.76,label,transform=ax.transAxes,fontsize=10,color=colors["muted"])
        ax.text(.075,.40,value,transform=ax.transAxes,fontsize=20,weight="bold",color=colors["teal"])
        ax.text(.075,.13,note,transform=ax.transAxes,fontsize=8,color=colors["muted"])
    ax=fig.add_axes([.085,.455,.84,.225],facecolor="white")
    series=monthly.payment_value_brl/1e6
    ax.plot(series.index, series, color=colors["teal"],lw=3,marker="o",ms=3.5)
    ax.set_ylim(0,series.max()*1.22)
    peak=series.idxmax()
    ax.scatter([peak],[series.loc[peak]],s=65,color=colors["amber"],zorder=10)
    ax.annotate(f"{peak:%b %Y}: R$ {series.loc[peak]:.2f}M",
                (peak,series.loc[peak]),xytext=(4,15),textcoords="offset points",
                color=colors["ink"],fontsize=10,weight="bold")
    ax.set_title("Monthly payment value",loc="left",fontsize=16,weight="bold",pad=12)
    ax.set_ylabel("R$ millions")
    ax.xaxis.set_major_locator(MonthLocator(interval=3));ax.xaxis.set_major_formatter(DateFormatter("%b %Y"))
    plt.setp(ax.get_xticklabels(),rotation=0,ha="center")
    ax.grid(axis="y",color=colors["line"],lw=.8); ax.set_axisbelow(True)
    ax=fig.add_axes([.225,.121,.335,.23],facecolor="white")
    display_names={"health_beauty":"Health & beauty","watches_gifts":"Watches & gifts",
                   "bed_bath_table":"Bed, bath & table","sports_leisure":"Sports & leisure",
                   "computers_accessories":"Computer accessories"}
    names=[display_names.get(c,c.replace("_"," ").title()) for c in category.category]
    bars=ax.barh(names,category.item_value_brl/1e6,color=colors["blue"],height=.58)
    ax.set_title("Top categories by item value",loc="left",fontsize=15,weight="bold",pad=11)
    ax.set_xlabel("R$ millions · product price excludes freight")
    ax.set_xlim(0,max(category.item_value_brl/1e6)*1.20)
    ax.bar_label(bars,labels=[f"{v:.2f}" for v in category.item_value_brl/1e6],padding=5,fontsize=9)
    ax.grid(axis="x",color=colors["line"],lw=.8);ax.set_axisbelow(True)
    ax=fig.add_axes([.671,.121,.254,.23],facecolor="white")
    bar_colors=[colors["teal"] if s=="On time" else colors["amber"] for s in reviews.delivery_status]
    bars=ax.bar(reviews.delivery_status,reviews.average_order_review,color=bar_colors,width=.55)
    ax.set_title("Delivery experience",loc="left",fontsize=15,weight="bold",pad=11)
    ax.set_ylabel("Avg. review score / 5")
    ax.set_ylim(0,5.2)
    ax.bar_label(bars,labels=[f"{v:.2f}" for v in reviews.average_order_review],padding=5,fontsize=14,weight="bold")
    ax.grid(axis="y",color=colors["line"],lw=.8);ax.set_axisbelow(True)
    fig.text(.052,.042,"Source: Brazilian E-commerce Public Dataset by Olist. All values in BRL; payment value is not net company revenue.",fontsize=9,color=colors["muted"])
    fig.text(.052,.021,"Late = delivered after the promised calendar date. Missing payments/reviews/dates excluded from the relevant metric.",fontsize=9,color=colors["muted"])
    destination.parent.mkdir(parents=True,exist_ok=True)
    fig.savefig(destination,dpi=150,facecolor=fig.get_facecolor())
    plt.close(fig)


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--data",type=Path,default=ROOT / "data/raw",help="Folder with the original Olist CSVs")
    args=p.parse_args()
    results=analyze(args.data)
    output=ROOT / "outputs"
    output.mkdir(exist_ok=True)
    for name, frame in results.items():
        frame.to_csv(output / f"{name}.csv",index=False)
    dashboard(results, ROOT / "visuals/validated_dashboard.png")
    print(results["kpis"].to_string(index=False))
    print("\nOrder grain and payment reconciliation: PASSED")
    print(f"Outputs: {output}")


if __name__ == "__main__":
    main()
