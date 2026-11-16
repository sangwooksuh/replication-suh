# Run from the repository root, or use build.R.
# Read saved estimates only. No model estimation or original data access.
out = "output/presentation"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
fig = read.csv("output/figure5.csv", check.names = FALSE)
published = read.csv("output/published_comparison.csv")
main = read.csv("output/table9.csv")
table9 = read.csv("output/table9_comparison.csv")
means = read.csv("output/descriptives.csv")
pre = read.csv("output/pretrend_test.csv")
spill = read.csv("output/spillover_comparisons.csv")
cov_check = read.csv("output/event_covariance_check.csv")
stopifnot(nrow(fig) == 30, nrow(main) == 1, nrow(spill) == 3)
stopifnot(all(abs(published$Published - published$Replicated) < 0.0005))

# Named numerical values for the LaTeX narrative.
counterfactual = means$Mean[1] + means$Mean[4] - means$Mean[3]
values = c(EffectMagnitude = sprintf("%.4f", abs(main$Estimate)), MainEffect = sprintf("%.4f", main$Estimate),
  MainLower = sprintf("%.4f", main$Lower), MainUpper = sprintf("%.4f", main$Upper),
  MainP = sprintf("%.4f", main$p), PercentEffect = sprintf("%.4f", -100*main$Estimate/counterfactual),
  Counterfactual = sprintf("%.4f", counterfactual), PreP = sprintf("%.4f", pre$p),
  PreF = sprintf("%.4f", pre$F), NegEigen = cov_check$Negative_eigenvalues,
  NegVariance = cov_check$Negative_variances,
  MinEigen = sprintf("%.4f", cov_check$Minimum_eigenvalue))
writeLines(paste0("\\newcommand{\\", names(values), "}{", values, "}"),
           file.path(out, "numbers.tex"))

# Comparisons use only published values available numerically.
write_comparison = function(keys, labels, filename) {
  d = published[match(keys, published$Result), ]
  stopifnot(!anyNA(d$Result))
  rows = paste0(labels, " & $", sprintf("%.3f", d$Published), "$ & $",
                sprintf("%.4f", d$Replicated), "$ \\\\")
  writeLines(c("\\begin{tabular}{lrr}\\toprule",
    " & Paper & Replication \\\\ \\midrule", rows,
    "\\bottomrule\\end{tabular}"), file.path(out, filename))
}
write_comparison(c("Essential", "Non-essential", "Analytics"),
                 c("Essential", "Non-essential", "Analytics"), "purpose_table.tex")
write_comparison(c("Collecting PII", "Collecting/sharing PII"),
                 c("Collect only", "Collect and share"), "privacy_table.tex")
write_comparison(c("Non-news", "Recreation"),
                 c("Non-news", "Recreation"), "publisher_table.tex")
write_comparison("High market share", "High market share", "provider_table.tex")
writeLines(c("\\begin{tabular}{lrr}\\toprule",
  " & Paper & Replication \\\\ \\midrule",
  paste0("DiD estimate & $", sprintf("%.3f", table9$Published[1]), "$ & $", values["MainEffect"], "$ \\\\"),
  paste0("95\\% CI & $[", sprintf("%.3f", table9$Published[2]), ", ", sprintf("%.3f", table9$Published[3]),
         "]$ & $[", values["MainLower"], ", ", values["MainUpper"], "]$ \\\\"),
  paste0("Observations & ", format(table9$Published[4], big.mark=","), " & ", format(table9$Replicated[4], big.mark=","), " \\\\"),
  paste0("$R^2$ & ", sprintf("%.3f", table9$Published[5]), " & ", sprintf("%.4f", table9$Replicated[5]), " \\\\"),
  "\\bottomrule\\end{tabular}"), file.path(out, "main_table.tex"))

# Redraw subsets at slide size using the report's saved confidence intervals.
forest = function(d, labels, filename, width = 10, height = 2.6, left = 12,
                   x_label = "Effect on number of trackers") {
  pdf(file.path(out, filename), width = width, height = height,
      family = "Helvetica", pointsize = 17, useDingbats = FALSE)
  par(mar = c(2.5, left, 0.3, 4), mgp = c(1.6, 0.5, 0), las = 1)
  y = nrow(d):1
  span = range(c(d$Lower, d$Upper, 0))
  pad = diff(span)*0.08
  plot(d$Estimate, y, type = "n", xlim = span + c(-pad, pad),
       ylim = c(0.5, nrow(d)+0.5), yaxt = "n", ylab = "", bty = "n",
       xlab = x_label)
  abline(v = 0, col = "#A7ADB3", lty = 2)
  axis(2, at = y, labels = labels, tick = FALSE, cex.axis = 0.98)
  segments(d$Lower, y, d$Upper, y, col = "#28648B", lwd = 2)
  points(d$Estimate, y, pch = 16, col = "#28648B", cex = 1.1)
  mtext(sprintf("%+.4f", d$Estimate), side = 4, at = y, las = 1, line = 0.3, cex = 0.85)
  dev.off()
}
select = function(panel, outcomes) {
  d = fig[fig$Panel == panel, ]
  d = d[match(outcomes, d$Outcome), ]
  stopifnot(!anyNA(d$Outcome))
  d
}
purpose = c("Essential", "Non-essential", "Advertising", "Analytics", "Content delivery network", "Hosting")
forest(select("Purpose and necessity", purpose),
       c("Essential", "Non-essential", "Advertising", "Analytics", "CDN", "Hosting"), "purpose.pdf")
forest(fig[fig$Panel == "Privacy", ],
       c("No personal data", "Collect only", "Collect and share", "Unknown"), "privacy.pdf")
pub_main = c("News publishers", "Non-news publishers", "Recreation", "Business")
d = select("Publisher type", pub_main)
forest(d, paste0(c("News", "Non-news", "Recreation", "Business"), " (", d$Publishers, ")"), "publishers.pdf")
forest(fig[fig$Panel == "Provider size", ], c("High market share", "Low market share"), "providers.pdf", height = 2.3)
forest(spill, c("EU users / EU publishers", "EU users / non-EU publishers", "US users / EU publishers"),
       "locations.pdf", width = 10, height = 2.6, left = 17,
       x_label = "Effect vs. US users on non-EU publishers")

inputs = c("output/figure5.csv", "output/published_comparison.csv", "output/table9.csv",
           "output/table9_comparison.csv", "output/descriptives.csv", "output/pretrend_test.csv",
           "output/spillover_comparisons.csv", "output/event_covariance_check.csv", "output/event_study.csv", "output/monthly_trends.csv")
write.csv(data.frame(File = inputs, MD5 = unname(tools::md5sum(inputs))),
          file.path(out, "inputs.csv"), row.names = FALSE)

# Wide, shallow panels keep both diagnostics readable on the same slide.
# The event-study coefficients and confidence intervals are unchanged.
monthly = read.csv("output/monthly_trends.csv")
monthly$date = as.Date(monthly$date)
event = read.csv("output/event_study.csv")
event$Month = as.Date(event$Month)
rollout = as.Date("2018-05-01")
ticks = as.Date(c("2017-05-01", "2018-01-01", "2018-05-01",
                 "2019-01-01", "2019-12-01"))
tick_labels = c("May 2017", "Jan 2018", "May 2018", "Jan 2019", "Dec 2019")
chart_setup = function(filename) {
  pdf(file.path(out, filename), width = 10, height = 2.25,
      family = "Helvetica", pointsize = 17, useDingbats = FALSE)
  par(mai = c(0.35, 0.85, 0.32, 0.65), mgp = c(2.1, 0.45, 0),
      las = 1, xaxs = "i")
}
chart_setup("monthly_trends.pdf")
eu = monthly[monthly$treated == 1, ]
control = monthly[monthly$treated == 0, ]
plot(eu$date, eu$n_trackers, type = "l", col = "#28648B", lwd = 2,
     ylim = c(0, 40), xaxt = "n", yaxt = "n", bty = "l",
     xlab = "", ylab = "Mean trackers")
axis(1, at = ticks, labels = tick_labels, cex.axis = 0.85)
axis(2, at = c(0, 20, 40))
lines(control$date, control$n_trackers, col = "#B45F06", lwd = 2, lty = 2)
abline(v = rollout, col = "#C62828", lty = 3, lwd = 1.3)
mtext("Average number of trackers", side = 3, adj = 0, line = 0.25, font = 2)
legend("topright", c("EU", "Non-EU", "GDPR"),
       col = c("#28648B", "#B45F06", "#C62828"), lty = c(1, 2, 3),
       lwd = c(2, 2, 1.3), horiz = TRUE, bty = "n", cex = 0.85)
dev.off()

chart_setup("event_study.pdf")
plot(event$Month, event$Estimate, type = "n",
     ylim = range(c(event$Lower, event$Upper), na.rm = TRUE),
     xaxt = "n", yaxt = "n", bty = "l", xlab = "", ylab = "DiD vs. Apr 2018")
axis(1, at = ticks, labels = tick_labels, cex.axis = 0.85)
axis(2, at = c(-6, -3, 0, 3, 6))
abline(h = 0, col = "#A7ADB3", lty = 2)
abline(v = rollout, col = "#C62828", lty = 3, lwd = 1.3)
segments(event$Month, event$Lower, event$Month, event$Upper, col = "#28648B")
lines(event$Month, event$Estimate, col = "#28648B", lwd = 1.4)
points(event$Month, event$Estimate, pch = 16, col = "#28648B", cex = 0.65)
points(as.Date("2018-04-01"), 0, pch = 21, bg = "white", col = "#28648B", cex = 0.8)
mtext("Event study: publisher-clustered 95% intervals", side = 3,
      adj = 0, line = 0.25, font = 2, cex = 0.9)
dev.off()
