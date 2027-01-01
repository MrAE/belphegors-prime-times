## trolley-fig.R -- in-column figure for Belphegor's Prime Times, issue -2
##
##  Run:  Rscript trolley-fig.R        (writes trolley-fig.pdf next to the script)
##  Base R only -- no packages needed.
##
##  The trolley problem: a runaway trolley will kill five people on the main
##  line unless a bystander pulls the lever, which diverts it to a branch with
##  one person.  Not pulling the lever is also a decision.  The heavy arrow shows
##  where the trolley goes if nobody touches the lever: towards the five.

ink    <- "#12100C"
accent <- "#8C1414"
rule   <- "#6E6250"

n_main <- 5L     # people on the track the trolley is currently set for
n_side <- 1L     # people on the branch

W <- 10; H <- 6.6
pdf("trolley-fig.pdf", width = 2.3, height = 2.3 * H / W, bg = "transparent",
    family = "Times")
par(mar = c(0, 0, 0, 0), xpd = NA)
plot.new(); plot.window(xlim = c(0, W), ylim = c(0, H), asp = 1)

## ---- a track segment: two rails plus sleepers ------------------------------
track <- function(x0, y0, x1, y1, gap = 0.11, tie = 0.2, step = 0.32) {
  len <- sqrt((x1 - x0)^2 + (y1 - y0)^2)
  ux <- (x1 - x0) / len; uy <- (y1 - y0) / len      # direction
  nx <- -uy; ny <- ux                                # normal
  for (s in c(-1, 1))
    segments(x0 + s * gap * nx, y0 + s * gap * ny,
             x1 + s * gap * nx, y1 + s * gap * ny, lwd = 0.9, col = ink)
  for (t in seq(step / 2, len, by = step))
    segments(x0 + t * ux - tie * nx, y0 + t * uy - tie * ny,
             x0 + t * ux + tie * nx, y0 + t * uy + tie * ny, lwd = 0.5, col = rule)
}

yM <- 3.4; yU <- 4.7; yL <- 2.1; xJ <- 4.5; xB <- 5.6
track(0.2, yM, xJ, yM)                 # main line
track(xJ, yM, xB, yU)                  # branch to the five
track(xB, yU, 9.7, yU)
track(xJ, yM, xB, yL)                  # branch to the one (the lever is set for the five)
track(xB, yL, 9.7, yL)
## the route the trolley will take if nobody touches the lever: a heavy arrow to the five
lines(c(3.75, xJ, xB), c(yM, yM, yU), lwd = 2.2, col = accent)
arrows(xB + 0.1, yU, 5.8, yU, length = 0.1, angle = 28, lwd = 2.2, col = accent)

## ---- stick figures ----------------------------------------------------------
person <- function(x, y, s = 0.9, col = ink, lean = 0) {
  symbols(x, y + 1.05 * s, circles = 0.2 * s, inches = FALSE, add = TRUE,
          fg = col, lwd = 0.9)
  segments(x, y + 0.85 * s, x, y + 0.42 * s, col = col, lwd = 0.9)           # torso
  segments(x, y + 0.42 * s, c(x - 0.2 * s, x + 0.2 * s), y, col = col, lwd = 0.9)  # legs
  segments(x - 0.27 * s, y + 0.62 * s, x + 0.27 * s, y + 0.62 * s, col = col, lwd = 0.9)  # arms
}
xs_main <- seq(6.2, by = 0.8, length.out = n_main)
xs_side <- 8.0 + 0.0 * seq_len(n_side)
for (x in xs_main) person(x, yU + 0.05)
for (x in xs_side) person(x, yL + 0.05)
stopifnot(length(xs_main) == 5, length(xs_side) == 1)

text(mean(range(xs_main)), yU + 1.65, "five", cex = 0.62, col = ink, font = 3)
text(xs_side[1], yL - 0.62, "one", cex = 0.62, col = ink, font = 3)

## ---- the trolley (travelling right) ----------------------------------------
rect(1.0, yM + 0.17, 3.7, yM + 1.25, border = accent, lwd = 1.1)
symbols(c(1.6, 3.1), rep(yM + 0.17, 2), circles = rep(0.19, 2), inches = FALSE,
        add = TRUE, fg = accent, bg = "white", lwd = 1.1)
text(2.35, yM + 0.76, "UNREGULATED", cex = 0.42, col = accent, font = 2)
segments(0.25, yM + 0.5, 0.85, yM + 0.5, col = accent, lwd = 0.8)           # speed lines
segments(0.45, yM + 0.8, 0.85, yM + 0.8, col = accent, lwd = 0.8)

## ---- lever and bystander ------------------------------------------------------
rect(3.7, 2.35, 4.2, 2.6, border = ink, lwd = 0.9)                          # base
segments(3.95, 2.6, 4.12, 3.1, col = accent, lwd = 1.6)                     # handle, thrown to the right
symbols(4.12, 3.12, circles = 0.07, inches = FALSE, add = TRUE, bg = accent, fg = accent)
bx <- 2.6; by <- 0.55
person(bx, by, s = 1.0)
segments(bx, by + 0.62, 4.02, 3.05, col = ink, lwd = 0.9)                   # arm to the lever
text(bx, by - 0.38, "you", cex = 0.6, col = ink, font = 3)
text(bx - 0.55, by + 1.62, "?", cex = 0.9, col = ink, font = 2)
dev.off()
cat("wrote trolley-fig.pdf\n")
