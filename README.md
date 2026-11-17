
## Data-Driven Category Selection

The project uses the World Bank's Women, Business
and the Law (WBL) 2026 dataset, covering 190 economies
and 10 women's rights categories.

To identify categories for deeper investigation,
the gap between Legal Framework (LF) and
Enforcement Perceptions (EP) scores was calculated
for each economy and category:

**LF–EP Gap = LF Score − EP Score**

The average LF–EP gap was then calculated for each
category, excluding missing values. The categories
were ranked from the highest to the lowest average gap.

### Selected Categories

| Rank | Category | Average LF–EP Gap |
|---|---|---:|
| 1 | Pay | 25.53 |
| 2 | Childcare | 21.79 |
| 3 | Work | 18.48 |

These three categories were selected because they
showed the highest average differences between
legal frameworks and perceived enforcement.

LF–SF gaps were also calculated to provide
additional context about supportive frameworks.

**Limitation:** Enforcement Perceptions reflects
expert assessments rather than directly observed
enforcement outcomes. Additionally, some economies
have missing EP scores, and average gaps do not
represent every economy's individual situation.

The calculations are reproducible using:
`wbl_dbt/models/analytics/mart_wbl_2026_economy_category_gaps.sql`
and
`wbl_dbt/models/analytics/mart_wbl_2026_category_summary.sql`.
