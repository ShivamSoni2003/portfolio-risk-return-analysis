# Portfolio Risk and Return Analysis in R
# Run top to bottom in RStudio (Ctrl+Enter line by line, or Source).

# install.packages(c('quantmod','PerformanceAnalytics','PortfolioAnalytics','ROI','ROI.plugin.quadprog','ROI.plugin.glpk','corrplot','ggplot2','dplyr','tidyr','xts','scales'))

# ---- packages ----
library(quantmod)
library(PerformanceAnalytics)
library(PortfolioAnalytics)
library(ROI)
library(ROI.plugin.quadprog)
library(ROI.plugin.glpk)
library(corrplot)
library(ggplot2)
library(dplyr)
library(tidyr)
library(xts)

# ---- settings ----
# Pick 8-12 stocks across different sectors. Change these to make the project yours.
tickers   <- c("AAPL", "MSFT",   # tech
               "JPM",  "BAC",    # banking
               "JNJ",  "UNH",    # healthcare
               "XOM",  "CVX",    # energy
               "PG",   "KO")     # consumer staples
benchmark <- "SPY"

start_date <- "2015-01-01"
end_date   <- "2025-12-31"

train_period <- "2015/2020"   # used to build portfolios
test_period  <- "2021/2025"   # used to evaluate them

rf <- 0.02   # assumed annual risk-free rate (state this in your write-up)

# ---- data ----
all_symbols <- c(tickers, benchmark)
getSymbols(all_symbols, src = "yahoo", from = start_date, to = end_date,
           auto.assign = TRUE)

# Adjusted close prices (adjusted for splits and dividends)
prices <- do.call(merge, lapply(all_symbols, function(s) Ad(get(s))))
colnames(prices) <- all_symbols
prices <- na.omit(prices)

# Daily returns
returns <- na.omit(Return.calculate(prices, method = "discrete"))

head(returns)

# ---- checks ----
sum(is.na(returns))
range(index(returns))

# ---- describe ----
desc <- data.frame(
  Ticker       = colnames(returns),
  Ann_Return   = as.numeric(Return.annualized(returns, scale = 252)),
  Ann_Vol      = as.numeric(StdDev.annualized(returns, scale = 252)),
  Sharpe       = as.numeric(SharpeRatio.annualized(returns, Rf = rf / 252, scale = 252)),
  Max_Drawdown = as.numeric(maxDrawdown(returns))
)
desc[, 2:5] <- round(desc[, 2:5], 3)
desc

# ---- correlation ----
corrplot(cor(returns[, tickers]), method = "color", type = "upper",
         addCoef.col = "black", number.cex = 0.6, tl.col = "black")

# ---- split ----
train <- returns[train_period]
test  <- returns[test_period]

c(train_days = nrow(train), test_days = nrow(test))

# ---- portfolios ----
# --- Base specification ---
base_spec <- portfolio.spec(assets = tickers)
base_spec <- add.constraint(base_spec, type = "full_investment")
base_spec <- add.constraint(base_spec, type = "box", min = 0, max = 0.30)

# --- 1. Equal weight ---
w_equal <- rep(1 / length(tickers), length(tickers))
names(w_equal) <- tickers

# --- 2. Minimum variance ---
spec_minvar <- add.objective(base_spec, type = "risk", name = "StdDev")
opt_minvar  <- optimize.portfolio(train[, tickers], spec_minvar,
                                  optimize_method = "ROI", trace = TRUE)
w_minvar <- extractWeights(opt_minvar)[tickers]

# --- 3. Maximum Sharpe ratio ---
spec_maxsr <- add.objective(base_spec, type = "return", name = "mean")
spec_maxsr <- add.objective(spec_maxsr, type = "risk",   name = "StdDev")
opt_maxsr  <- optimize.portfolio(train[, tickers], spec_maxsr,
                                 optimize_method = "ROI", maxSR = TRUE, trace = TRUE)
w_maxsr <- extractWeights(opt_maxsr)[tickers]

weights_tbl <- data.frame(Ticker = tickers,
                          Equal_Weight = round(w_equal, 3),
                          Min_Variance = round(w_minvar, 3),
                          Max_Sharpe   = round(w_maxsr, 3),
                          row.names = NULL)
weights_tbl

# ---- weights-plot ----
weights_tbl %>%
  pivot_longer(-Ticker, names_to = "Portfolio", values_to = "Weight") %>%
  ggplot(aes(Ticker, Weight, fill = Portfolio)) +
  geom_col(position = "dodge") +
  scale_y_continuous(labels = scales::percent) +
  labs(title = "Portfolio weights (set from 2015-2020 data)", y = "Weight") +
  theme_minimal()

# ---- frontier ----
spec_ef <- add.objective(base_spec, type = "return", name = "mean")
spec_ef <- add.objective(spec_ef,   type = "risk",   name = "StdDev")

ef <- create.EfficientFrontier(train[, tickers], spec_ef,
                               type = "mean-StdDev", n.portfolios = 25)

chart.EfficientFrontier(ef, match.col = "StdDev", n.portfolios = 25,
                        main = "Efficient Frontier (2015-2020)",
                        RAR.text = "Sharpe", tangent.line = FALSE)

# ---- backtest ----
build_port <- function(w, R) {
  Return.portfolio(R[, tickers], weights = w, rebalance_on = "months")
}

rp_equal  <- build_port(w_equal,  test)
rp_minvar <- build_port(w_minvar, test)
rp_maxsr  <- build_port(w_maxsr,  test)

comparison <- merge.xts(rp_equal, rp_minvar, rp_maxsr, test[, benchmark])
colnames(comparison) <- c("Equal Weight", "Min Variance", "Max Sharpe", "S&P 500 (SPY)")

charts.PerformanceSummary(comparison,
                          main = "Out-of-sample performance, 2021-2025",
                          colorset = c("steelblue", "darkgreen", "firebrick", "black"))

# ---- metrics ----
spy_col <- comparison[, "S&P 500 (SPY)"]

metrics <- data.frame(
  Portfolio    = colnames(comparison),
  Ann_Return   = as.numeric(Return.annualized(comparison, scale = 252)),
  Ann_Vol      = as.numeric(StdDev.annualized(comparison, scale = 252)),
  Sharpe       = as.numeric(SharpeRatio.annualized(comparison, Rf = rf / 252, scale = 252)),
  Max_Drawdown = as.numeric(maxDrawdown(comparison)),
  VaR_95_Daily = -as.numeric(VaR(comparison, p = 0.95, method = "historical")),
  Beta_vs_SPY  = unname(sapply(colnames(comparison), function(n)
                   as.numeric(CAPM.beta(comparison[, n], spy_col, Rf = rf / 252))))
)
metrics[, 2:7] <- round(metrics[, 2:7], 3)
metrics

# ---- drawdown ----
chart.Drawdown(comparison, main = "Drawdowns, 2021-2025",
               legend.loc = "bottomleft",
               colorset = c("steelblue", "darkgreen", "firebrick", "black"))
