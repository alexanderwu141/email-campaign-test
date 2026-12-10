# Data

## Source

[Kevin Hillstrom's MineThatData E-Mail Analytics and Data Mining Challenge](https://blog.minethatdata.com/2008/03/minethatdata-e-mail-analytics-and-data.html) (2008), accessed through the `scikit-uplift` package (`fetch_hillstrom`).

64,000 customers who bought in the past 12 months were randomly split into three email groups (men's email, women's email, no email), and their visits, purchases and spending were measured over the following two weeks.

## How to obtain

`data/raw/` is git-ignored, so the CSV is not in this repo. To create it:

1. Requirements: `pip install scikit-uplift`.
2. Run `notebooks/get_data.ipynb`. It downloads the data and saves it as `data/raw/hillstrom.csv`.

## What the data looks like

First five rows of `hillstrom.csv`:

```bash
python -c "import pandas as pd; print(pd.read_csv('data/raw/hillstrom.csv').head(5))"
```

```
   recency history_segment  history  mens  womens   zip_code  newbie channel        segment  visit  conversion  spend
0       10  2) $100 - $200   142.44     1       0  Surburban       0   Phone  Womens E-Mail      0           0    0.0
1        6  3) $200 - $350   329.08     1       1      Rural       1     Web      No E-Mail      0           0    0.0
2        7  2) $100 - $200   180.65     0       1  Surburban       1     Web  Womens E-Mail      0           0    0.0
3        9  5) $500 - $750   675.83     1       0      Rural       1     Web    Mens E-Mail      0           0    0.0
4        2    1) $0 - $100    45.34     1       0      Urban       0     Web  Womens E-Mail      0           0    0.0
```

| Column | Meaning | Example values |
| --- | --- | --- |
| `recency` | Months since last purchase | 1 to 12 |
| `history_segment` | Spending in the past year, as a band | `1) $0 - $100` |
| `history` | Dollars spent in the past year | 142.44 |
| `mens` | 1 = bought men's merchandise in the past year | 0 / 1 |
| `womens` | 1 = bought women's merchandise in the past year | 0 / 1 |
| `zip_code` | Type of area the customer lives in | Urban, Surburban (sic), Rural |
| `newbie` | 1 = new customer in the past 12 months | 0 / 1 |
| `channel` | How they bought in the past year | Web, Phone, Multichannel |
| `segment` | Which group they were in (the treatment) | Mens E-Mail, Womens E-Mail, No E-Mail |
| `visit` | 1 = visited the website in the next two weeks | 0 / 1 |
| `conversion` | 1 = bought something in the next two weeks | 0 / 1 |
| `spend` | Total dollars spent in the next two weeks | 0.0 for most customers |

- **Before the email:** `recency`, `history_segment`, `history`, `mens`, `womens`, `zip_code`, `newbie` and `channel` describe the customer before the campaign. Only these are used for balance checks and subgroups.
- **Treatment:** `segment` is the group each customer was randomly assigned to.
- **Outcomes:** `visit`, `conversion` and `spend` measure what happened in the two weeks after the emails.

## Known issues

- `zip_code` has the typo `Surburban`. It is kept as is, and the analysis uses the original spelling.
- Two `history_segment` values contain commas (`6) $750 - $1,000` and `7) $1,000 +`), so they are quoted in the CSV.
- `spend` is 99.1% zeros, and highly skewed among buyers (median <span>$</span>80.80, 99th percentile <span>$</span>499). This is why spend is checked with a bootstrap as well as a t-test.
- Every customer has `mens = 1`, `womens = 1` or both; no one has neither. So "not past men's buyers" is the same group as "women's only", and "not past women's buyers" is the same as "men's only".

## How the data was prepared

- **No rows were removed:** all 64,000 customers are used.
- **Loading:** `sql/00_load.sql` loads the CSV into PostgreSQL, with `numeric` types for money.
- **Checks** (`sql/01_checks.sql` and the notebook): no missing values; no spend without a purchase; group sizes match the planned three-way split (chi-square p = 0.90); and every pre-email column is balanced across groups (all |SMD| < 0.02).
- **Columns created during analysis:** the channel and zip dummies (for the balance check) and the subgroup definitions (recency bands, median split on `history`) are created in `notebooks/analysis.ipynb` only.