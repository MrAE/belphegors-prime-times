## a117966-fig.R -- in-column figure for Belphegor's Prime Times, issue -1
##
##  Run:  Rscript a117966-fig.R        (writes a117966-fig.pdf next to the script)
##  Base R only -- no packages needed.
##
##  OEIS A117966: balanced-ternary enumeration of the integers.
##  Write n in ternary, replace each digit 2 by -1, read the result in base 3.
##  a(0..) = 0, 1, -1, 3, 4, 2, -3, -2, -4, 9, 10, 8, ...

ink    <- "#12100C"
accent <- "#8C1414"
rule   <- "#6E6250"

a117966 <- function(n) {
  vapply(n, function(m) {
    if (m == 0) return(0)
    d <- integer(0)
    while (m > 0) { d <- c(m %% 3L, d); m <- m %/% 3L }
    d[d == 2L] <- -1L
    sum(d * 3^((length(d) - 1):0))
  }, numeric(1))
}

## ---- check against the data line printed on the OEIS page (n = 0..72) -------
oeis <- c(0,1,-1,3,4,2,-3,-2,-4,9,10,8,12,13,11,6,7,5,-9,-8,-10,-6,-5,-7,-12,
          -11,-13,27,28,26,30,31,29,24,25,23,36,37,35,39,40,38,33,34,32,18,19,
          17,21,22,20,15,16,14,-27,-26,-28,-24,-23,-25,-30,-29,-31,-18,-17,-19,
          -15,-14,-16,-21,-20,-22,-36)
stopifnot(all(a117966(0:(length(oeis) - 1)) == oeis))
cat("matches", length(oeis), "OEIS terms\n")

## ---- figure -----------------------------------------------------------------
N <- 0:80                       # raise to e.g. 0:242 for more of the pattern
a <- a117966(N)

pdf("a117966-fig.pdf", width = 2.3, height = 1.8, bg = "transparent",
    family = "serif")
par(mar = c(2.8, 3.0, 0.6, 0.5), mgp = c(1.8, 0.5, 0),
    col = ink, col.axis = ink, col.lab = ink, fg = rule,
    cex.axis = 0.8, cex.lab = 0.9, tcl = -0.25)
plot(N, a, type = "n", xlab = expression(n), ylab = expression(a(n)))
abline(h = 0, col = rule, lwd = 0.6, lty = 3)
points(N, a, pch = 21, bg = ifelse(a < 0, accent, ink), col = ink,
       cex = 0.5, lwd = 0.4)
invisible(dev.off())
cat("wrote a117966-fig.pdf\n")
