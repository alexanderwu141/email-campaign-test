# Does an email campaign pay off? An A/B test on 64,000 customers

Both emails raised spending, and the men's email raised it the most: <span>$</span>0.77 more per customer than no email, and about <span>$</span>0.30 of profit per customer after costs. Sending the men's email to everyone is the recommended choice.

## Question

An online clothing store wanted to know whether an email could bring past customers back to buy more. 64,000 past customers were randomly split into three roughly equal groups:

- **Men's email:** received an email advertising men's clothing
- **Women's email:** received an email advertising women's clothing
- **No email:** received no email

Since the groups were picked at random, the email is the only thing that set them apart, so any difference in spending comes from the email. The main measure was **average spend per customer** in the two weeks after the emails, including customers who spent nothing. The metrics and the decision rule were set in the [analysis plan](analysis_plan.md) before any results were examined.

The data comes from Kevin Hillstrom's MineThatData challenge (2008); see [data/README.md](data/README.md) for details.

## Methods

- **Checked the groups first.** No missing data, the three groups were the expected sizes, and had similar past spending, locations and purchase channels before the emails.
- **Tested whether each difference was real or just luck.** A 95% confidence interval is calculated with each metric. If the whole interval is above zero, the email clearly helped.
- **Double-checked the spending results** with a bootstrap (reshuffling the data thousands of times), because 99% of customers spent nothing, which can skew standard tests. Both methods agreed.
- **Built a profit model in Excel** to see whether the extra spending covers the cost of sending.

Tools: PostgreSQL, Python and Excel.

## Results

| Compared with no email | Men's email | Women's email |
| --- | --- | --- |
| Extra spend per customer ($) | +0.77 (+0.49 to +1.05) | +0.42 (+0.17 to +0.68) |
| Visited the website | 18.3% vs 10.6% | 15.1% vs 10.6% |
| Made a purchase | 1.25% vs 0.57% | 0.88% vs 0.57% |

![Extra spend per customer for each comparison, with 95% CIs](figures/spend_effect.png)

![Visit and purchase rates by group](figures/visit_and_conversion_rates.png)

- **Both emails worked:** every interval is above zero.
- **The men's email worked best.** It beat the women's email by <span>$</span>0.35 per customer, though that margin is less certain (CI +<span>$</span>0.03 to +<span>$</span>0.66).
- **More buyers, not bigger orders.** The emails raised the visit and conversion rate, more than doubling purchases for the men's email. But people who bought spent about the same per order in every group.

## Who responds best: subgroups

![Extra spend per customer by type of customer, with 95% CIs](figures/subgroup_lifts.png)

- The men's email worked for every type of customer. Its effect was largest for customers who had bought both men's and women's clothing before, but that group is small and its confidence interval is wide, so the size of the effect is uncertain.
- The women's email only clearly worked for customers who had bought only women's clothing, and even for them it did no better than the men's email.
- How recently or how much people had bought before made no clear difference.

## Is it worth sending?

Profit per customer = extra spend × 40% margin − <span>$</span>0.01 to send the email.

| | Men's email | Women's email |
| --- | --- | --- |
| Profit per customer ($) | 0.30 | 0.16 |
| Profit per customer, worst case ($) | 0.18 | 0.06 |
| Email cost at which it stops paying ($) | 0.31 | 0.17 |

Both emails make money even in the worst case. They would stay profitable even if sending cost ten times more or the margin were much lower. The full model is in [excel/roi_model.xlsx](excel/roi_model.xlsx).

## Recommendation

**Send the men's email to everyone.** It raised spend per customer more than the women's email, stays profitable under every assumption tested, and no subgroup of customers responded better to the women's email than to the men's email.

## Limitations

- The data is from one campaign in 2008, and only covers two weeks, so long-term effects of the email, like later purchases or unsubscribes, weren't measured.
- The profit model assumes a cost and margin; real figures may differ.
- The customer-type breakdowns are exploratory, and some groups are small.

## Repository and how to reproduce

```
analysis_plan.md     what was planned, written before the results
data/README.md       where the data comes from and what each column means
sql/                 loading, checking and summarizing the data in PostgreSQL
notebooks/           downloading the data and the statistical analysis
excel/               the profit model
figures/, outputs/   charts and result tables
```

1. Run `notebooks/get_data.ipynb` to download the data (needs `pip install scikit-uplift`).
2. From the repo root, load it: `createdb hillstrom`, then `psql hillstrom -f sql/00_load.sql`, and run the other SQL files the same way.
3. Run `notebooks/analysis.ipynb` from top to bottom.
