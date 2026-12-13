# Portfolio Risk and Return Analysis in R

**Question:** Does a diversified, optimized portfolio deliver better risk-adjusted returns than the S&P 500?

**[View the full report with charts](https://Shivamsoni2003 (Shivamsoni2003).github.io/portfolio-risk-return-analysis/portfolio_analysis.html)**

## Overview
I built three portfolios from 10 large-cap U.S. stocks across five sectors, set their weights using 2015-2020 data, and tested how they performed out of sample in 2021-2025 against the S&P 500 (SPY).

- **Stocks:** AAPL, MSFT, JPM, BAC, JNJ, UNH, XOM, CVX, PG, KO
- **Data:** Daily adjusted prices from Yahoo Finance (2015-2025)
- **Portfolios:** Equal weight, minimum variance, maximum Sharpe ratio (long only, max 30% per stock)
- **Assumptions:** 2% annual risk-free rate, monthly rebalancing, no transaction costs or taxes

## Key results (out of sample, 2021-2025)

| Portfolio | Ann. return | Volatility | Sharpe | Max drawdown | Beta |
|---|---|---|---|---|---|
| Equal weight | 15.9% | 13.9% | 0.99 | 14.0% | 0.66 |
| Min variance | 8.8% | 13.0% | 0.56 | 15.3% | 0.33 |
| Max Sharpe | 12.5% | 18.7% | 0.62 | 22.0% | 0.87 |
| S&P 500 (SPY) | 14.6% | 17.1% | 0.76 | 24.5% | 1.00 |

**Takeaways**
- The simple equal-weight portfolio had the best risk-adjusted performance, beating the S&P 500 with lower volatility and a smaller drawdown.
- The minimum variance portfolio cut risk but gave up too much return, because it concentrated in defensive stocks.
- The max-Sharpe portfolio did not hold up out of sample, which is consistent with optimization overfitting to past returns.

## Charts
The full report includes a correlation heatmap, portfolio weights, the efficient frontier, cumulative out-of-sample performance, and drawdown charts. To show them here, save screenshots from the knitted report into an `images/` folder and add lines like:

`![Out-of-sample performance](images/performance.png)`

## Methods
- Returns and risk metrics: `quantmod`, `PerformanceAnalytics`
- Optimization and efficient frontier: `PortfolioAnalytics`, `ROI`, `CVXR`
- Metrics: annualized return and volatility, Sharpe ratio, max drawdown, 95% historical VaR, beta vs. SPY

## Files
- `portfolio_analysis.Rmd`: full report (code and write-up); knit to HTML
- `portfolio_analysis.R`: same code as a plain script
- `portfolio_analysis.html`: knitted report with charts

## How to run
1. Install R and RStudio.
2. Install packages: `quantmod`, `PerformanceAnalytics`, `PortfolioAnalytics`, `ROI`, `ROI.plugin.quadprog`, `ROI.plugin.glpk`, `CVXR`, `corrplot`, `ggplot2`, `dplyr`, `tidyr`, `xts`, `rmarkdown`, `knitr`.
3. Open `portfolio_analysis.Rmd` in RStudio and click **Knit**.

## Limitations
Past performance does not predict future results. One train/test split is not conclusive, and the sample is small and survivorship-biased (today's large companies). Results exclude transaction costs and taxes.

## Author
Shivam Soni | [GitHub](https://github.com/Shivamsoni2003 (Shivamsoni2003)) | [LinkedIn](https://www.linkedin.com/in/
shivam-soni-7a8250204) 
