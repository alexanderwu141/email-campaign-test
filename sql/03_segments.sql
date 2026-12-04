-- 03_segments.sql: spend per customer by subgroup.
-- Lifts are each email vs no email, within the subgroup. Averages only: 
-- CIs, p-values and the matching check are in notebooks/analysis.ipynb.
-- Run from the repo folder: psql hillstrom -f sql/03_segments.sql


-- S1: past men's buyers vs not
SELECT
    mens,
    COUNT(*) AS n,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Mens E-Mail'), 2)                                                         AS mens_spend,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Womens E-Mail'), 2)                                                       AS womens_spend,
    ROUND(AVG(spend) FILTER (WHERE segment = 'No E-Mail'), 2)                                                           AS none_spend,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Mens E-Mail') - AVG(spend) FILTER (WHERE segment = 'No E-Mail'), 2)       AS mens_lift,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Womens E-Mail') - AVG(spend) FILTER (WHERE segment = 'No E-Mail'), 2)     AS womens_lift
FROM customers
GROUP BY mens
ORDER BY mens;
-- Result: Among customers who had not bought men's clothing, both emails raised spend by about
-- the same amount: +$0.62 (men's email) and +$0.63 (women's email).
-- Among past men's buyers, the men's email raised spend by +$0.90 and the women's email by +$0.26.
-- So the men's email works better on past men's buyers (+$0.90 vs +$0.62), while the women's
-- email works worse on them (+$0.26 vs +$0.63).


-- S2: past women's buyers vs not
SELECT
    womens,
    COUNT(*) AS n,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Mens E-Mail'), 2)                                                         AS mens_spend,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Womens E-Mail'), 2)                                                       AS womens_spend,
    ROUND(AVG(spend) FILTER (WHERE segment = 'No E-Mail'), 2)                                                           AS none_spend,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Mens E-Mail') - AVG(spend) FILTER (WHERE segment = 'No E-Mail'), 2)       AS mens_lift,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Womens E-Mail') - AVG(spend) FILTER (WHERE segment = 'No E-Mail'), 2)     AS womens_lift
FROM customers
GROUP BY womens
ORDER BY womens;
-- Result: Among customers who had not bought women's clothing, the men's email raised spend by
-- +$0.68 and the women's email by +$0.28.
-- Among past women's buyers, the men's email raised spend by +$0.84 and the women's email by +$0.54.
-- The men's email has the larger lift in both rows, but the women's email's lift nearly doubles
-- among past women's buyers (+$0.54 vs +$0.28). Together with S1, each email does relatively
-- better with customers who already buy that category.


-- S3: men's only / women's only / both (same variables as S1–S2, split three ways)
SELECT
    CASE
        WHEN mens = 1 AND womens = 1 THEN 'both'
        WHEN mens = 1 THEN 'mens_only'
        ELSE 'womens_only'
    END AS past_buyer_type,
    COUNT(*) AS n,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Mens E-Mail'), 2)                                                         AS mens_spend,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Womens E-Mail'), 2)                                                       AS womens_spend,
    ROUND(AVG(spend) FILTER (WHERE segment = 'No E-Mail'), 2)                                                           AS none_spend,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Mens E-Mail') - AVG(spend) FILTER (WHERE segment = 'No E-Mail'), 2)       AS mens_lift,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Womens E-Mail') - AVG(spend) FILTER (WHERE segment = 'No E-Mail'), 2)     AS womens_lift
FROM customers
GROUP BY past_buyer_type
ORDER BY past_buyer_type;
-- Result: Among women's-only buyers, the two emails tie: +$0.62 (men's) vs +$0.63 (women's).
-- Among men's-only buyers, the men's email leads: +$0.68 vs +$0.28.
-- Among customers who bought both, the men's email leads by far: +$1.82 vs +$0.16.
-- So the men's email's overall lead comes from men's-only and "both" customers; for women's-only
-- buyers the women's email does just as well. The "both" group is small, so its +$1.82 is 
-- the least certain number here.


-- S4: recency 1–3, 4–6, 7–12 months
SELECT
    CASE
        WHEN recency <= 3 THEN '1-3'
        WHEN recency <= 6 THEN '4-6'
        ELSE '7-12'
    END AS recency_band,
    COUNT(*) AS n,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Mens E-Mail'), 2)                                                         AS mens_spend,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Womens E-Mail'), 2)                                                       AS womens_spend,
    ROUND(AVG(spend) FILTER (WHERE segment = 'No E-Mail'), 2)                                                           AS none_spend,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Mens E-Mail') - AVG(spend) FILTER (WHERE segment = 'No E-Mail'), 2)       AS mens_lift,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Womens E-Mail') - AVG(spend) FILTER (WHERE segment = 'No E-Mail'), 2)     AS womens_lift
FROM customers
GROUP BY recency_band
ORDER BY recency_band;
-- Result: The men's email's lift is largest for the most recent customers: +$1.05 (1–3 months)
-- vs +$0.49 (4–6) and +$0.69 (7–12).
-- The women's email shows no clear pattern: +$0.36, +$0.67, +$0.35.


-- S5: past big spenders (history at or above the median) vs the rest
WITH med AS (
    SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY history) AS med_history
    FROM customers
)
SELECT
    CASE WHEN history >= med_history THEN 'big_spender' ELSE 'small_spender' END AS spender,
    COUNT(*) AS n,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Mens E-Mail'), 2)                                                         AS mens_spend,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Womens E-Mail'), 2)                                                       AS womens_spend,
    ROUND(AVG(spend) FILTER (WHERE segment = 'No E-Mail'), 2)                                                           AS none_spend,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Mens E-Mail') - AVG(spend) FILTER (WHERE segment = 'No E-Mail'), 2)       AS mens_lift,
    ROUND(AVG(spend) FILTER (WHERE segment = 'Womens E-Mail') - AVG(spend) FILTER (WHERE segment = 'No E-Mail'), 2)     AS womens_lift
FROM customers
CROSS JOIN med
GROUP BY spender
ORDER BY spender;
-- Result: The men's email's lift is about twice as large for past big spenders (+$1.02) as for
-- the rest (+$0.52). The women's email's lift is similar in both groups (+$0.37 vs +$0.47).