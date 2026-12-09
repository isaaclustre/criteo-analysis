# Does Advertisting Create Customers?

Tableau Visualization: https://public.tableau.com/app/profile/isaac.lustre/viz/DoesAdvertisingCreateProfitACriteoIncrementalityAnalysis_/Decision

<p align="center">
  <a href="https://public.tableau.com/app/profile/isaac.lustre/viz/DoesAdvertisingCreateProfitACriteoIncrementalityAnalysis_/Decision">
    <img src="assets/preview.png" alt="Dashboard preview" width="700">
  </a>
</p>

An A/B testing analysis that (1) determines whether Criteo's data set was truly randomized, (2) identifies whether their ad campaigns significantly increases
conversion rate, (3) finds the relationship the effect of ads and a person's features, and (4) establishes when Criteo's ads are a smart business decision. 

## Summary

1. Equivalence testing indicates that the standardized features between the treated and held-out groups are equivalent. Their differences fall
within ± 0.1 standard deviations. 
2. The raw difference in conversion rate (lift) is 0.115 percentage points. The relative lift is 59%. Adjusting for the features via a logistic regression
model gives a lift of 0.094. 
3. 3.126% of treated people became customers because of their exposure to an ad. 
4. Whether Criteo's services are worth it or not depends on the cost of per 1000 impressions, the number of impressions made by one exposed user, 
and how the profit made on an incremental purchase. Out of 245 scenarios, the raw lift was significantly above 196 of the break-even lifts. For another
48 scenarios, the raw lift was significantly below the break-even lift, and for one scenario the decision was inconclusive. 

## Business problem

A retargeting advertiser pays for every 1000 impressions on their ads, rather than conversions. An advertiser makes a decision based off 
of **incrementality**: the conversions that would not have happened if not for the ads. Recording this would require foresight into what an 
ad-exposed user would have done if they untreated; so, we must estimate it with an experiment that randomly witholds the campaign from part
of the audience. This project uses one such experiment the following two questions: 
1. Does the campaign create customers at all?
2. At what combination of impression price and profit per sale does the campaign stop becoming worth it?

### Analytical Questions and Key Performance Indicators

The business problem becomes testable when split into the following questions: 

**Claim 1: Does the campaign do anything at all?**

$$H_0:\ \tau = 0$$
$$ H_1:\ \tau \neq 0$$

where τ is the difference in conversion rate between users assigned to the campaign and users randomly held out of it. 
Rejecting the null establishes that the ads cause purchases. It does not establish that they are worth buying.

**Claim 2 — Does the campaign do enough to pay for itself?**

$$H_0:\ \tau \leq \tau_{BE}$$
$$H_1:\ \tau > \tau_{BE}$$

where τ_BE is the break-even lift: the smallest effect at which profits from incremental purchases covers the costs of buying impressions. 
Across 14 million users, Claim 1 will reject for effects far too small to matter commercially, so Claim 2 is the one the budget actually turns on. 
Because neither impression price nor profit per purchase was recorded in the data, Claim 2 is tested across a grid of plausible values for both. 

| KPI | Definition | Why it is measured |
|---|---|---|
| **Conversion rate** | Share of users who make a purchase during the observation window | The outcome the campaign intends to increase |
| **ITT lift (τ)** | The difference in conversion rate between the treated and non-treated groups | The primary effect. Defined on assignment rather than exposure, so it inherits the randomization and stays unbiased |
| **Relative lift** | τ divided by the control conversion rate | Percentage points alone don't reveal whether 0.1 pp is trivial or a near-doubling of a small baseline |
| **Exposed-user effect** | τ divided by the exposure rate | How much effect an ad has on someone who seen one. Diagnostic, not decisional — the exposed are auction-selected, so this does not forecast what expanding reach would buy |
| **Visit-rate lift** | The difference in website visit rate between the treated and non-treated groups | Upstream guardrail. An effect on purchases with no effect on visits would point to a measurement fault |
| **Cost per incremental conversion** | Campaign cost per treated user, divided by τ | Converts the statistical result into a price the advertiser can hold against its own margin |
| **Break-even lift (τ_BE)** | Cost per treated user divided by profit per purchase | The threshold in Claim 2 |

**Decision rule.** For each combination of impression price and profit per purchase, the campaign is judged by a one-sided test at α = 0.05:
- **Keep** — τ is significantly above τ_BE
- **Cut** — τ is significantly below τ_BE
- **Re-test** — neither, meaning the experiment is inconclusive

The third verdict is deliberate. A rule that only ever returns Keep or Cut forces a call the evidence does not support.


## Data

[**Criteo Uplift Modeling Dataset v2.1**](https://ailab.criteo.com/criteo-uplift-prediction-dataset/), released by Criteo AI Lab alongside Diemert et al., *A Large Scale Benchmark for Uplift Modeling* (AdKDD 2018). The data is assembled from several incrementality tests — randomized trials in which a portion of the audience is deliberately prevented from being targeted — which is what makes a causal reading of it legitimate.

One row is one user.

| | |
|---|---|
| Rows | 13,979,592 |
| Assigned to campaign / held out | 85% / 15% |
| Of those assigned, actually shown an ad | 3.6% |
| Overall conversion rate | 0.292% |
| Overall visit rate | 4.70% |

| Field | Type | Meaning |
|---|---|---|
| `f0`–`f11` | float | Anonymized user features. Names are withheld and the values randomly projected |
| `treatment` | binary | 1 = assigned to the campaign, 0 = randomly held out |
| `exposure` | binary | 1 = an ad was actually served to this user |
| `visit` | binary | User visited the advertiser's site |
| `conversion` | binary | User made a purchase |

The difference between `treatment` and `exposure` is key. Treatment assignment is randomized, whereas exposure is not. A user is only exposed to an ad if 
Criteo's bidder won an auction for them. Additionally, individuals are deemed more likely to be are also more likely to be exposed. 

### Assumptions made in place of missing data.

The data supports clean analysis of the campaign's lift and effect, but contains no information regarding campaign costs nor conversion profits.

| Missing | Why it's missing | Assumption |
|---|---|---|
| **Cost per thousand impressions** | No spend data of any kind | $2–$10 |
| **Impressions per exposed user** | `exposure` is binary: it records that at least one ad was served, not how many | 1 to 30 |
| **Profit per purchase** | No basket values, prices or margins | $1 to $50 |

Three further limits are not assumptions but hard ceilings on what can be claimed:

- **Feature semantics.** `f0`–`f11` are randomly projected, so the analysis can establish *that* the effect varies across users and *how much*, but never 
*for whom*. A finding that `f3` moderates the effect cannot be translated into a targeting rule.
- **No timestamps.** Nothing supports a time-series view, so novelty effects, decay, and the length of the observation window are all outside the data.

## Method

The analysis is done in eight steps grouped into four chapters. Step 1 determines if treatment assignment random and unbiased. 
Steps 2-4 measures the lift and effect. Steps 5-6 determines if the effect is uniform or concentrated across the 12 features. 
The final two steps decide whether or not Criteo is worth it. 

| Step | What it establishes |
|---|---|
| Step 1: Covariate balance via equivalence test | The assignments were random and unbiased. Run as two one-sided tests against a ±0.1 SD tolerance, not as an ordinary test: at 14M rows a conventional test rejects on differences too small to matter, and failing to reject would be absence of evidence rather than evidence of balance |
| Step 2: Two-proportion z-test on conversion rate | The campaign-wide effect, defined on assignment so it inherits the randomization. Pooled standard error for the test and unpooled for the interval, since the two serve different purposes |
| Step 3: Logistic regression, average marginal effect | Whether the effect survives covariate adjustment. Reported as a marginal effect rather than an odds ratio because odds ratios are non-collapsible. They shift when covariates are added even with no confounding present, so they cannot be compared against step 2 |
| Step 4: Exposed-user effect versus the naive comparison | What the ad does to a user who actually sees one, and how much the naive comparison would have overestimated it. Quantifies the auction's selection directly |
| Step 5: Likelihood ratio test for effect uniformity | Whether the effect is uniform across users at all. A single omnibus test on 12 interaction terms, asked before any individual interaction is examined, so that the question "does heterogeneity exist" is answered independently of "which feature carries it" |
| Step 6: Per-feature interactions, Benjamini–Hochberg corrected | Finds where features are most affected. Controls the false discovery rate using the Benjamini-Hochberg procedure. |
| Step 7: Bootstrap confidence intervals | Intervals for the quantities: relative lift, exposed-user effect, cost per incremental conversion. Their sampling distributions are skewed, and the cost ratio diverges as the denominator approaches zero, so a normal approximation is not safe |
| Step 8: Break-even lift and the keep/cut rule | Converts the estimate into a decision across the grid of cost and margin assumptions |


Steps 1 through 4 and 7 through 8 use the full sample. Steps 5 and 6 do not, for the reason below.

### Why a discovery/confirmation split

Step 6 searches twelve interaction terms for the ones that look real. Any procedure that selects a hypothesis *because* it looked large and then reports a p-value 
for that same hypothesis on the same data is answering a question it has already peeked at. The selected coefficients are biased away from zero because selecting 
on the extreme of a noisy set guarantees that noise is part of what got selected. This is the winner's curse, and Benjamini–Hochberg does 
not fix it: FDR control bounds how many discoveries are false, while saying nothing about how overstated the surviving estimates are.

The remedy is to pay for the search with data that is never used to confirm it. Before any outcome was examined, the 13,979,592 rows were split in half at random 
with a fixed seed. Steps 5 and 6 run entirely on the **discovery** half, where the search is unconstrained and the estimates are allowed to be optimistic. The 
surviving interactions are then re-tested on the **confirmation** half, which has seen no selection decision and therefore returns an estimate that is unbiased for 
the hypotheses actually being asked.

Each stage runs on roughly 7 million rows rather than 14 million, so the discovery stage has less power to find a true interaction. That trade is affordable 
here and would not be in a smaller experiment — at a few thousand rows, splitting would leave neither half able to resolve anything. The scale of this dataset 
is what makes the procedure applicable.

> **Reproducibility.** The split is assigned in PostgreSQL with `setseed(0.1234)` before `random() < 0.5`, which makes it reproducible given the same load order. 
Rebuilding the raw table from scratch and re-running the build scripts in sequence reproduces the same split.

| Quantity | Point Estimate | 95% CI | Base |
|---|---|---|---|
| Campaign effect on conversion (ITT) | 0.115 pp | (0.108, 0.122) | per user assigned |
| Covariate-adjusted effect | 0.0938 pp | (0.0872, 0.1003) | per user assigned |
| Exposed-user effect | 3.196 pp | (3.009, 3.383) | per user exposed |
| Relative lift | 59.45% | (54.35, 64.75) | - |

## Recommendation

**Keep the campaign, and stop evaluating it with the dashboard comparison.**

The campaign's impact is quite significant. Assignment to the campaign raised conversion by 0.115 pp, a 59% increase over the held-out baseline. Adjusting 
for the 12 user features yields an increase of 0.0938, which is still 48% above the baseline. On top of this, the equivalence tests showed that the features
passed randomization checks, further adding rigor to their impact. There is no implication that the ads do nothing. 

Whether the effect is worth buying is a separate question. Every combination of impression price and profit per purchase was tested separately, and all of them 
reduce to the same comparison: cost per incremental conversion against profit per purchase. Across the full grid — impression prices from $2 to $10 per thousand, 
1 to 30 impressions per exposed user — this campaign buys an incremental conversion for between $0.06 and $9.39. Depending on an advertiser's scenario, the 
decision follows immediately. 

The second half of the recommendation is about measurement, and it is the more valuable one. The platform-style comparison of exposed against unexposed users 
puts the effect of an ad at 5.259 pp. The experiment puts it at 3.196 pp. This 2.06 pp difference comes from the ad auction 
selecting users who were already likely to buy, and it inflates the apparent effect by 65%. Any future campaign evaluated without a holdout group will carry an 
error of roughly that size, in that direction. The holdout costs 15% of reach, in exchange for added rigor. 

### When the campaign is worth running

The campaign is profitable when:

$$k \times \text{CPM} \;<\; 32\,m$$

where *k* = impressions per exposed user, *CPM* = cost per 1000 impressions, and *m* = profit per purchase. 

The cost of serving ads to one exposed user must stay below roughly 3.2% of what a purchase earns — which is just the exposed-user effect of 3.196 pp restated as a budget constraint. 
Every cell of the decision matrix is essentially this one equality.

Three things follow:

**Margin decides it, not media price.** If the profit margin is at least $10, the campaign will always yield a conversion rate that exceeds the break even point, 
even if *CPM* or *k* are low. If profits are low, Then more scenarios start to indicate that the campaign is not worth it. 

**Frequency and price are the same lever.** They enter only as a product, so capping impressions per user at 15 instead of 30 is exactly equivalent to negotiating 
CPM down by half. Whichever is cheaper to achieve is the one to pursue.

**The inconclusive region is thin.** At 14 million users the estimate is precise enough that almost every cell resolves to a clear Keep or Cut; only scenario 
sat within a few percent of break-even and returend inconclusive. Knowing the profit per purchase is the primary binding constraint, rather than the limitations
of the experiment. 

## Limitations

**The absolute numbers are not Criteo's.** The public release was sub-sampled non-uniformly, by design, so that the true incrementality level could not be 
recovered from it. Every rate and dollar figure here demonstrates the method; none benchmarks the company. A reader should take the procedure seriously, but be
more cautions around the levels.

**The economics are assumed.** Nothing in the dataset records ad costs, impression counts, nor profits. The break-even surface rests entirely 
on a grid of plausible values for these three quantities, and if real conditions fall outside $2–$10 CPM, 1–30 impressions per user, or $1-$50 profit per purchase, 
the conclusion has to be recomputed. 

**Conversions are treated equal.** Since conversions are binary and there is no transaction, conversions are treated equally when they might not be.

**The exposed-user effect does not forecast expansion.** 3.196 pp describes users the auction chose to bid on. Users it currently declines are declined precisely 
because the bidder judges them less likely to convert, so extending reach would almost certainly buy a smaller effect per impression. Nothing here estimates how 
much smaller.

**Heterogeneity is detected but not actionable.** The omnibus test establishes that the effect varies across the users' features, and specific interactions survive correction. 
But `f0`–`f11` are randomly projected for anonymity, so no targeting rule can be written from them. Where effect varies features cannot be singled out. 

**No time dimension exists.** Without timestamps there is no way to assess novelty effects, decay, or whether a campaign producing 0.115 pp in this window would 
still do so after sustained exposure.

**The split costs power.** Running steps 5 and 6 on half the data each is makes the heterogeneity claim vlaid, but it also means weak true interactions may have gone 
undetected in the discovery stage. The interactions reported here are a lower bound on what exists. 

## Repository structure

```
criteo-testing/
├── README.md
├── requirements.txt
├── .gitignore
├── sql/                          # builds the database
│   ├── initial_data.sql          # raw table + analysis table with fixed split
│   ├── standardized_data.sql     # standardized feature view
│   └── logit_dataframe.sql       # model input
├── queries/                      # analysis queries, by step
│   ├── confirm_clean.sql
│   ├── step2_queries.sql
│   ├── step4_queries.sql
│   └── step6_queries.sql
├── python/
│   ├── download_data.ipynb       # fetches the raw file
│   └── hypothesis_tests.ipynb    # all eight steps
├── data/
│   ├── raw/                      # gitignored, regenerate from the notebook
│   └── processed/                # exported CSVs, sourced by Tableau
├── tableau/
│   └── Does Advertising Create Profit_ A Criteo Incrementality Analysis._v2026.2.twbx
└── assets/
    └── preview.png
```

## Reproducing

Requires Python 3.10 or newer and PostgreSQL 16 or newer.

**1. Environment**

```bash
git clone https://github.com/isaaclustre/criteo-testing.git
cd criteo-testing
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
```

**2. Fetch the raw data**

Run `python/download_data.ipynb`. It pulls `criteo-research-uplift-v2.1.csv.gz` (297 MB) from Hugging Face into `data/raw/`, which is gitignored.

**3. Create the database and the empty table**

```bash
createdb criteo
```

Then run only the first statement of `sql/initial_data.sql` — the `CREATE TABLE criteo_raw` block. Stop before `setseed`.

**4. Load the CSV**

```bash
gunzip -c data/raw/criteo-research-uplift-v2.1.csv.gz | \
  psql criteo -c "\copy criteo_raw FROM STDIN WITH (FORMAT csv, HEADER true)"
```

Verify: `SELECT COUNT(*) FROM criteo_raw;` should return **13,979,592**.

Optionally run `queries/confirm_clean.sql`, which checks that the four label columns hold only 0 and 1, that no conversion occurs without a visit, and that no column contains nulls. 
All three should come back clean.

**5. Build the analysis tables**

Run the remainder of `sql/initial_data.sql`, starting at `SELECT setseed(0.1234);`. This assigns row ids and draws the discovery/confirmation split. Then:

```bash
psql criteo -f sql/standardized_data.sql   # standardized_features, step1_group_stats
psql criteo -f sql/logit_dataframe.sql     # logit_df
```

**6. Run the analysis**

Open `python/hypothesis_tests.ipynb` and run all cells. It prompts for the Postgres password via `getpass` and connects to `localhost:5432/criteo`. 
All eight steps execute in order and write their outputs to `data/processed/`.

> **On reproducing the split exactly.** `setseed(0.1234)` fixes the sequence of values `random()` returns, but those values are assigned to rows in the order 
Postgres scans them — and `row_number() OVER ()` has no `ORDER BY`, so ids follow scan order too. Loading this CSV once, in one `\copy`, into a freshly created 
table reproduces the same split every time. Loading it in pieces, in a different order, or after any `UPDATE` or `DELETE` will not. Steps 5 and 6 depend on the split, 
so a reviewer who reorders the load will see different interaction results but the same overall conclusion.

## Tech stack

| | |
|---|---|
| **PostgreSQL 16** | All data preparation: loading 14M rows, standardizing the twelve features against pooled means, computing per-arm group statistics, and assigning the discovery/confirmation split |
| **Python 3.11** | pandas and NumPy for data handling, SciPy for the test distributions, statsmodels for the logistic regressions and Benjamini–Hochberg correction, SQLAlchemy and psycopg2 for the database connection |
| **Jupyter** | The analysis notebook, run end to end |
| **Tableau Public** | Two linked dashboards with live parameters for cost, frequency, and margin |

## Author

**Isaac Lustre**, Applied Mathematics, University of Southern California.
https://www.linkedin.com/in/isaac-lustre-548a71318/