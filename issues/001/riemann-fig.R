## riemann-fig.R -- front-page figure for Belphegor's Prime Times, issue -1
##
##  Run:  Rscript riemann-fig.R        (writes riemann-fig.pdf next to the script)
##  Base R only -- no packages needed.
##
##  Left panel : Hardy's Z-function  Z(t) = exp(i*theta(t)) * zeta(1/2 + i t).
##               Z is real, and its real zeros are exactly the zeros of zeta on
##               the critical line Re(s) = 1/2.  The Riemann Hypothesis says
##               EVERY non-trivial zero is of this kind.
##  Right panel: the path t -> zeta(1/2 + i t) in the complex plane.
##               Each non-trivial zero on the line is a pass through the origin.

## ---- colours (match bpt-style.sty) -----------------------------------------
ink    <- "#12100C"
accent <- "#8C1414"
rule   <- "#6E6250"

## ---- zeta(s) for complex s: Borwein's algorithm (alternating eta series) ----
zeta_borwein <- function(s, n = 120) {
  k  <- 0:n
  ## d_j = n * sum_{i=0}^{j} (n+i-1)! 4^i / ((n-i)! (2i)!)
  term <- n * exp(lgamma(n + k) + k * log(4) - lgamma(n - k + 1) - lgamma(2 * k + 1))
  d <- cumsum(term)
  dn <- d[n + 1]
  j <- 0:(n - 1)
  eta <- -(1 / dn) * sum((-1)^j * (d[j + 1] - dn) * exp(-s * log(j + 1)))
  eta / (1 - 2^(1 - s))
}
zeta_vec <- function(s) vapply(s, zeta_borwein, complex(1))

## ---- Riemann-Siegel theta (Stirling series; accurate for t >= 10) ----------
theta <- function(t)
  (t / 2) * log(t / (2 * pi)) - t / 2 - pi / 8 + 1 / (48 * t) + 7 / (5760 * t^3)

hardyZ <- function(t) {
  z <- exp(1i * theta(t)) * zeta_vec(0.5 + 1i * t)
  Re(z)                                        # imaginary part is ~1e-12
}

## ---- sanity checks (fail loudly rather than print a wrong figure) ----------
stopifnot(abs(zeta_borwein(2) - pi^2 / 6) < 1e-12)
stopifnot(abs(zeta_borwein(0.5 + 0i) - (-1.4603545088095868)) < 1e-10)
chk <- exp(1i * theta(30)) * zeta_borwein(0.5 + 30i)
stopifnot(abs(Im(chk)) < 1e-6)

## ---- locate zeros of Z(t) on [10, tmax] -------------------------------------
tmax  <- 65
tt    <- seq(10, tmax, by = 0.02)
zz    <- hardyZ(tt)
flip  <- which(zz[-length(zz)] * zz[-1] < 0)
zeros <- vapply(flip, function(i)
  uniroot(hardyZ, c(tt[i], tt[i + 1]), tol = 1e-10)$root, numeric(1))
cat("zeros found:", length(zeros), "\n")
print(round(zeros, 6))                       # 14.134725 21.022040 25.010858 ...

## ---- figure ----------------------------------------------------------------
pdf("riemann-fig.pdf", width = 7.2, height = 2.9, bg = "transparent",
    family = "serif")
par(mfrow = c(1, 2), mar = c(3.0, 3.2, 1.6, 0.8), mgp = c(1.8, 0.5, 0),
    col = ink, col.axis = ink, col.lab = ink, col.main = ink, font.main = 1,
    fg = rule, cex.axis = 0.8, cex.lab = 0.9, cex.main = 0.95, tcl = -0.25)

## left: Hardy Z-function with zeros marked
plot(tt, zz, type = "n", xlab = expression(t), ylab = expression(Z(t)),
     main = "Hardy's Z-function on the critical line",
     xlim = c(10, tmax), ylim = c(-4.2, 4.2))
abline(h = 0, col = rule, lwd = 0.8)
lines(tt, zz, col = ink, lwd = 1.1)
points(zeros, rep(0, length(zeros)), pch = 21, bg = accent, col = ink,
       cex = 0.85, lwd = 0.6)

## right: zeta(1/2 + i t) as a curve in the complex plane
ts  <- seq(0, tmax, by = 0.02)
zs  <- zeta_vec(0.5 + 1i * ts)
plot(Re(zs), Im(zs), type = "n", asp = 1,
     xlab = expression(Re~zeta(1/2 + i*t)), ylab = expression(Im~zeta(1/2 + i*t)),
     main = "The same curve, in the complex plane")
abline(h = 0, v = 0, col = rule, lwd = 0.6, lty = 3)
lines(Re(zs), Im(zs), col = ink, lwd = 0.8)
points(0, 0, pch = 21, bg = accent, col = ink, cex = 1.1, lwd = 0.6)
invisible(dev.off())
cat("wrote riemann-fig.pdf\n")
