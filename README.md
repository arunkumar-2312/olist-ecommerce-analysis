# Olist E-commerce Sales \& Customer Analysis

End-to-end analysis of \~96,000 delivered orders from a Brazilian online marketplace, using **MySQL** for analysis and **Power BI** for the dashboard.

## Business problem

Management wants to understand:

1. How is the business growing, and where does revenue come from?
2. Are customers coming back?
3. Is delivery performance hurting customer satisfaction?
4. Which sellers and categories need attention?

## Dataset

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle): \~99k orders, Sep 2016 to Oct 2018. Eight tables used: customers, orders, order\_items, order\_payments, order\_reviews, products, sellers, category\_translation. The raw CSVs are not included in this repo; download them from Kaggle.

## Key findings

|Area|Finding|
|-|-|
|Headline|\~96.5K delivered orders, 13.22M BRL revenue, 137.04 average order value|
|Growth|Nov 2017 was the peak month (987,765, +52.4% MoM). Four of the top five months are in 2018, so growth was sustained, not a one-off spike|
|Categories|Revenue is diversified. Top 8 categories = 54.5% of revenue; health\_beauty leads at 9.3%|
|Geography|SP = 38.3% of revenue; SP + RJ + MG = 63.4%|
|Retention|Only **3.00%** of 93,358 customers (2,801) ordered again|
|Delivery|\~8% of orders arrived late: 31.3 vs 10.8 delivery days, review score **2.57 vs 4.29**|
|Late-delivery hotspots|AL, MA, PI, CE, SE, BA have the highest late rates|
|Sellers|Seller 7c67e144 ranks 5th by revenue (185k) but has a 3.35 average review|
|Payments|Credit card \~77% of orders (3.5 installments on average); boleto \~20%|

## Recommendations

1. **Fix delivery reliability first.** Late orders are only \~8% but score \~40% lower.
2. **Launch a retention program.** 97% of customers buy only once.
3. **Monitor high-revenue, low-rated sellers** with a quality watchlist.
4. **Reduce geographic concentration** by testing growth outside the Southeast, after checking delivery performance there.
5. **Build promotions around installments**, which fit how customers pay.

## Dashboard

!\[Executive Summary](docs/images/page1\_executive\_summary.png)
!\[Customers and Geography](docs/images/page2\_customers\_geography.png)
!\[Delivery and Satisfaction](docs/images/page3\_delivery\_satisfaction.png)

## Assumptions

* Only `delivered` orders are used for revenue and delivery analysis.
* Trends cover Jan 2017 to Aug 2018 (data outside this window is sparse).
* Revenue = `SUM(price)`, excluding freight.
* Repeat customers are identified with `customer\\\_unique\\\_id`, not `customer\\\_id`.
* Review scores are averaged per order (about 547 orders have multiple reviews).

## SQL skills demonstrated

Joins across 5+ tables, CTEs, window functions (`LAG`, `RANK`, running `SUM() OVER`), `CASE` logic, date functions, views, data quality checks.

## Repository structure

```
olist-ecommerce-analysis/
├── README.md
├── data/                  # (https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce?resource=download)
├── sql/
│   ├── 00\\\_create\\\_tables\\\_and\\\_load.sql
│   ├── 01\\\_headline\\\_kpis.sql
│   ├── 02\\\_monthly\\\_revenue.sql
│   ├── 03\\\_category\\\_pareto.sql
│   ├── 04\\\_revenue\\\_by\\\_state.sql
│   ├── 05\\\_repeat\\\_purchase.sql
│   ├── 06\\\_delivery\\\_vs\\\_reviews.sql
│   ├── 07\\\_top\\\_sellers.sql
│   ├── 08\\\_payment\\\_behavior.sql
├── dashboard/
│   └── olist\\\_dashboard.pbix
└── docs/
    ├── assumptions.md
    ├── project\\\_report.pdf
    └── images/
```

## How to reproduce

1. Download the dataset from Kaggle and unzip the CSVs.
2. In MySQL 8.0+, run `sql/00\\\_create\\\_tables\\\_and\\\_load.sql` (update the file paths to your CSV folder; `local\\\_infile` must be enabled).
3. Run `sql/01` to `sql/08` in order to reproduce each analysis.
4. Open `dashboard/olist\\\_dashboard.pbix` in Power BI Desktop and point the MySQL connection to your local `olist` database.

## Tools

MySQL 8.0 and MySQL Workbench, Power BI Desktop (DAX), GitHub.

## Limitations and next steps

* Review scores exist only for reviewed orders; the delivery-vs-review result shows association, not proof of causation.
* Next: cohort retention, RFM segmentation, checking whether seller 7c67e144's rating is driven by late deliveries, and mapping delays by seller-to-customer state.

## Author

**\[Arunkumar]** | \[linkedin.com/in/arunhonna] | \[arunkumar.s.honna@gmail.com]

