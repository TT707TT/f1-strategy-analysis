# F1 Performance & Investment Analysis

A SQL portfolio project analyzing 70+ years of Formula 1 data to answer questions 
a constructor's strategy and commercial teams would actually ask.

## Business Scenario

A data analyst supporting a Formula 1 constructor's strategy and commercial 
team is using historical race data to answer two linked questions:

1. **On-track performance** — which drivers and strategies (pit stops, race craft, 
   consistency) actually affects results?
2. **Resource allocation & value** — which drivers and teams represent strong 
   long-term value versus high-variance risk, to inform decisions on driver 
   contracts and sponsorship investment?

## Data Source

[Formula 1 World Championship (1950-2020)](https://www.kaggle.com/datasets/rohanrao/formula-1-world-championship-1950-2020) 
by Rohan Rao, via Kaggle.

## Tools

SQLite, queried via VS Code

## Methodology Notes

- **Type cleanup:** the raw CSV import loaded every column as TEXT. All tables were 
  rebuilt with proper INTEGER/REAL typing and `\N` placeholders converted to true 
  NULLs before analysis (see `00_setup_clean_types.sql`).

- **Modern-era cutoff (2010+):** several queries restrict to 2010 onward. Earlier 
  eras had much higher mechanical DNF rates and smaller, less standardized grids, 
  which distort comparisons (e.g., a driver's "positions gained" or "head-to-head 
  win rate" can be inflated by unreliable competitors ). 
  Where this cutoff is used, it's noted in the query comment.
  
- **2010 scoring-system change:** F1 changed its points system in 2010 (10-8-6... 
  to 25-18-15...). Any year-over-year comparison spanning 2009→2010 is excluded, 
  since it would mechanically inflate results regardless of real improvement.


## Section 1: On-Track Performance & Strategy

*(01_performance_queries.sql)*

- **Foundation check (Q1):** win totals match known F1 history, validating the 
  dataset and join logic before building further.
  
- **Reliability risk (Q2, Q3):** even restricted to 2010+, DNF rate still tracks 
  team resourcing. New entrants and budget-constrained teams show meaningfully 
  higher DNF rates than top-tier teams. Street circuits also show elevated 
  retirement rates. 
  **Recommendation:** circuit-level and team-level DNF history is a legitimate 
  input for risk-tolerance and spare-parts logistics planning.

- **Pit stop execution (Q4):** modern pit stop times cluster within ~2 seconds 
  across the entire grid. 
  **Recommendation:** pit crew speed is no longer a meaningful competitive 
  differentiator at the top level. Investment in this area has diminishing 
  returns compared to other performance levers.

- **Driver skill isolation (Q5, Q7):** teammate head-to-head and genuine 
  comeback-drive counts (isolating penalty-driven starts from real recoveries) 
  both provide skill signals independent of car performance. 
  **Recommendation:** 
  these metrics are more useful than raw win totals when evaluating a driver 
  candidate's ability separate from their equipment.

- **Trajectory over snapshots (Q6, Q8):** year-over-year points swings and 
  in-season momentum reveal trends a single end-of-season table hides (e.g., 
  Red Bull and McLaren's 2011 surges; the closeness of the 2021 title fight). 
  **Recommendation:** trajectory data should inform forward-looking resourcing 
  decisions more than a single season's final standings.

## Section 2: Value & Investment Lens

*(02_value_investment_queries.sql)*

- **Undervalued talent (Q9):** drivers like Barrichello and Coulthard posted 
  elite podium counts without ever winning a title, largely due to being paired 
  with a dominant teammate rather than a lack of skill. 
  **Recommendation:** 
  podium consistency, not championships alone, should be used to identify 
  underrated free-agent talent.

- **Predictability as an asset (Q10):** two drivers can have similar average 
  output but very different volatility (e.g., Verstappen vs. Hamilton; Bottas as 
  a boom-bust case relative to peers). **Recommendation:** sponsorship decisions 
  should weigh consistency alongside average performance, not average performance 
  alone.

- **Contract risk over career stage (Q11):** career decline is usually gradual, 
  not sudden — but the *shape* of a driver's final seasons (steady plateau vs. 
  late cliff) is a better risk signal than the simple gap between peak and final 
  output. 
  **Recommendation:** weight a veteran's last 2-3 seasons' trend more heavily 
  than their career-best season when evaluating contract renewal risk.

- **Rookie performance is a weak signal (Q12):** some of the sport's greatest 
  drivers (Hamilton, Verstappen) had unremarkable rookie seasons, while several 
  strong rookie seasons were followed by sharp decline. 
  **Recommendation:** teams should avoid over-weighting a rookie year, positive 
  or negative, when deciding whether to extend a young driver's contract.

