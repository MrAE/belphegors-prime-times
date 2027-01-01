## satellites-fig.R -- in-column figure for Belphegor's Prime Times, issue -2
##
##  Run:  Rscript satellites-fig.R   (writes satellites-fig.pdf and satellites-fig.svg)
##  Needs the CRAN package 'maps' (Debian/Ubuntu: apt install r-cran-maps).
##
##  An orthographic view of the Earth "from space": real coastlines, a lat/long
##  graticule, three inclined orbital shells of satellites, cross-links between
##  neighbouring satellites, and two-way links to real ground stations.
##
##  The projection is the textbook one.  With the view centred on (phi0, lam0),
##    x = cos(phi) sin(lam - lam0)
##    y = cos(phi0) sin(phi) - sin(phi0) cos(phi) cos(lam - lam0)
##  and a point is on the near side iff
##    sin(phi0) sin(phi) + cos(phi0) cos(phi) cos(lam - lam0) > 0.
##  Satellites are handled in 3-D: a circular orbit of radius a (Earth radii) in a
##  plane of inclination i and ascending node Omega is
##    P(t) = a (cos t * u + sin t * v),  u = (cos O, sin O, 0),
##    v = (-sin O cos i, cos O cos i, sin i),
##  and is projected onto the screen axes (east, north), with depth along the line
##  of sight.  A point beyond the limb is hidden iff it is behind the disc.
##
##  NOT TO SCALE: orbital radii are exaggerated so the satellites can be seen.
##  (Starlink-type orbits sit at about 1.09 Earth radii; here they are 1.16 to 1.34.)

suppressPackageStartupMessages(library(maps))

ink <- "#000000"
rad <- pi / 180

## ---- view --------------------------------------------------------------
phi0 <- 36 * rad            # latitude at the centre of the view
lam0 <- -98 * rad           # longitude at the centre of the view
ez <- c(cos(phi0) * cos(lam0), cos(phi0) * sin(lam0), sin(phi0))    # towards the viewer
ex <- c(-sin(lam0), cos(lam0), 0)                                   # screen right (east)
ey <- c(-sin(phi0) * cos(lam0), -sin(phi0) * sin(lam0), cos(phi0))  # screen up (north)

xyz <- function(lat, lon) {            # degrees -> unit vector (rows = points)
  la <- lat * rad; lo <- lon * rad
  cbind(cos(la) * cos(lo), cos(la) * sin(lo), sin(la))
}
proj <- function(P) cbind(x = drop(P %*% ex), y = drop(P %*% ey), d = drop(P %*% ez))
shown <- function(S) S[, "d"] > 0 | S[, "x"]^2 + S[, "y"]^2 > 1     # not hidden by the Earth

## ---- coastlines: country outlines minus the borders two countries share -----
## The country polygons do not share vertices exactly, so an edge is called a border
## when another polygon has an edge within about 0.05 degrees of its midpoint.
w <- map("world", plot = FALSE, fill = TRUE)         # closed country polygons: shared borders occur twice
lon <- w$x; lat <- w$y
n <- length(lon)
poly <- cumsum(is.na(lon))                                   # polygon id of each vertex
a <- which(!is.na(lon[-n]) & !is.na(lon[-1]))                # edges i -> i+1
cell <- 0.05
cellkey <- function(x, y) paste(floor(x / cell), floor(y / cell))
m <- pmax(1L, ceiling(pmax(abs(lon[a + 1L] - lon[a]), abs(lat[a + 1L] - lat[a])) / 0.02))   # samples per edge
ei <- rep(seq_along(a), m); tt <- (sequence(m) - 0.5) / rep(m, m)
sx <- lon[a][ei] + tt * (lon[a + 1L] - lon[a])[ei]; sy <- lat[a][ei] + tt * (lat[a + 1L] - lat[a])[ei]
have <- unique(data.frame(key = cellkey(sx, sy), poly = poly[a][ei]))   # which polygons occupy each cell
cnt <- table(have$key)
mx <- (lon[a] + lon[a + 1L]) / 2; my <- (lat[a] + lat[a + 1L]) / 2; mp <- poly[a]
border <- rep(FALSE, length(a))
for (dx in -1:1) for (dy in -1:1) {
  k <- cellkey(mx + dx * cell, my + dy * cell)
  tot <- as.integer(cnt[k]); tot[is.na(tot)] <- 0L
  own <- paste(k, mp) %in% paste(have$key, have$poly)
  border <- border | (tot - own) > 0
}
once <- a[!border]                                             # coastline edges only
cx <- rbind(lon[once], lon[once + 1L]); cy <- rbind(lat[once], lat[once + 1L])

## split each edge into pieces of at most ~0.5 degrees, then keep the near side
dens <- function(cx, cy, step = 0.5) {
  m <- pmax(1L, ceiling(pmax(abs(cx[2, ] - cx[1, ]), abs(cy[2, ] - cy[1, ])) / step))
  idx <- rep(seq_along(m), m); t0 <- (sequence(m) - 1) / rep(m, m); t1 <- sequence(m) / rep(m, m)
  list(x0 = cx[1, idx] + t0 * (cx[2, idx] - cx[1, idx]), y0 = cy[1, idx] + t0 * (cy[2, idx] - cy[1, idx]),
       x1 = cx[1, idx] + t1 * (cx[2, idx] - cx[1, idx]), y1 = cy[1, idx] + t1 * (cy[2, idx] - cy[1, idx]))
}
dd <- dens(cx, cy)
A <- proj(xyz(dd$y0, dd$x0)); B <- proj(xyz(dd$y1, dd$x1))
near <- A[, "d"] > 0 & B[, "d"] > 0

## ---- ground stations (real) and a few user terminals --------------------
stations <- data.frame(
  name = c("Fairbanks", "Vandenberg", "Wallops Island", "Kourou", "Santiago"),
  lat  = c(64.86, 34.74, 37.94, 5.24, -33.15),
  lon  = c(-147.52, -120.57, -75.46, -52.77, -70.67))
users <- data.frame(
  name = c("New York", "Los Angeles", "Chicago", "Houston", "Miami", "Mexico City", "Toronto", "Denver"),
  lat  = c(40.71, 34.05, 41.88, 29.76, 25.76, 19.43, 43.65, 39.74),
  lon  = c(-74.01, -118.24, -87.63, -95.37, -80.19, -99.13, -79.38, -104.99))

## ---- satellites -------------------------------------------------------------
shell <- function(a, incl, omega, N, phase) {
  i <- incl * rad; O <- omega * rad
  u <- c(cos(O), sin(O), 0); v <- c(-sin(O) * cos(i), cos(O) * cos(i), sin(i))
  orbit <- function(t) a * (cos(t) %o% u + sin(t) %o% v)
  list(a = a, orbit = orbit, N = N, phase = phase * rad,
       tang = function(t) -sin(t) %o% u + cos(t) %o% v)       # velocity direction
}
shells <- list(
  shell(1.16, 53, 100, 7, 33),
  shell(1.25, 87,  25, 6, 62),
  shell(1.34, 70, 200, 5, 20))

## ---- device ----------------------------------------------------------------
Lim <- 1.42
draw <- function() {
  par(mar = c(0, 0, 0, 0), xpd = NA)
  plot.new(); plot.window(xlim = c(-Lim, Lim), ylim = c(-Lim, Lim), asp = 1)

  th <- seq(0, 2 * pi, length.out = 400)
  ## orbits: every part of each ring that is not hidden behind the Earth, as fine dotted ellipses
  tt <- seq(0, 2 * pi, length.out = 721)
  for (s in shells) {
    S <- proj(s$orbit(tt)); ok <- shown(S)
    seg <- cumsum(c(1, diff(ok) != 0)); seg[!ok] <- NA
    for (g in unique(na.omit(seg))) { r <- which(seg == g)
      if (length(r) > 1) lines(S[r, "x"], S[r, "y"], lty = "11", lwd = 0.45, col = ink) }
  }

  ## the Earth: limb, graticule, coastlines
  for (la in seq(-60, 60, by = 30)) {                              # parallels
    lo <- seq(-180, 180, by = 2); S <- proj(xyz(rep(la, length(lo)), lo)); ok <- S[, "d"] > 0
    seg <- cumsum(c(1, diff(ok) != 0)); seg[!ok] <- NA
    for (g in unique(na.omit(seg))) { r <- which(seg == g); if (length(r) > 1) lines(S[r, "x"], S[r, "y"], lwd = 0.2, col = ink) }
  }
  for (lo in seq(-180, 150, by = 30)) {                            # meridians
    la <- seq(-90, 90, by = 2); S <- proj(xyz(la, rep(lo, length(la)))); ok <- S[, "d"] > 0
    seg <- cumsum(c(1, diff(ok) != 0)); seg[!ok] <- NA
    for (g in unique(na.omit(seg))) { r <- which(seg == g); if (length(r) > 1) lines(S[r, "x"], S[r, "y"], lwd = 0.2, col = ink) }
  }
  segments(A[near, "x"], A[near, "y"], B[near, "x"], B[near, "y"], lwd = 0.45, col = ink)
  lines(cos(th), sin(th), lwd = 1.1, col = ink)

  ## ground stations (triangles) and user terminals (dots)
  S0 <- proj(xyz(stations$lat, stations$lon)); S0v <- S0[, "d"] > 0.05
  U0 <- proj(xyz(users$lat, users$lon));       U0v <- U0[, "d"] > 0.05
  tri <- function(x, y, r = 0.034) polygon(x + c(-r, r, 0), y + c(-r * 0.8, -r * 0.8, r * 1.1), col = ink, border = ink)
  for (i in which(U0v)) points(U0[i, "x"], U0[i, "y"], pch = 21, cex = 0.45, bg = NA, col = ink, lwd = 0.6)
  for (i in which(S0v)) tri(S0[i, "x"], S0[i, "y"])

  ## satellites: positions, visibility, links
  sat <- do.call(rbind, lapply(seq_along(shells), function(k) { s <- shells[[k]]
    t <- s$phase + 2 * pi * (0:(s$N - 1)) / s$N
    P <- s$orbit(t); S <- proj(P); Tg <- s$tang(t)
    data.frame(shell = k, idx = 0:(s$N - 1), t = t, px = P[, 1], py = P[, 2], pz = P[, 3],
               x = S[, "x"], y = S[, "y"], d = S[, "d"], tx = Tg %*% ex, ty = Tg %*% ey) }))
  sat$vis <- shown(cbind(x = sat$x, y = sat$y, d = sat$d))
  Psat <- as.matrix(sat[, c("px", "py", "pz")])

  ## cross-links: neighbours in the same shell
  for (k in seq_along(shells)) { r <- which(sat$shell == k); N <- length(r)
    for (j in seq_len(N)) { p <- r[j]; q <- r[j %% N + 1]
      if (sat$vis[p] && sat$vis[q])
        segments(sat$x[p], sat$y[p], sat$x[q], sat$y[q], lty = "22", lwd = 0.5, col = ink) } }

  ## two-way links: each terminal talks to the satellite highest above its horizon
  link <- function(lat, lon, minel = 12) {
    s <- xyz(lat, lon)[1, ]
    sinel <- (Psat %*% s - 1) / sqrt(rowSums((Psat - matrix(s, nrow(Psat), 3, byrow = TRUE))^2))
    sinel[!sat$vis] <- -1
    j <- which.max(sinel); if (sinel[j] > sin(minel * rad)) j else NA }
  twoway <- function(x0, y0, x1, y1) arrows(x0, y0, x1, y1, code = 3, length = 0.035, angle = 22, lwd = 0.5, col = ink)
  for (i in which(S0v)) { j <- link(stations$lat[i], stations$lon[i]); if (!is.na(j)) twoway(S0[i, "x"], S0[i, "y"], sat$x[j], sat$y[j]) }
  for (i in which(U0v)) { j <- link(users$lat[i],    users$lon[i]);    if (!is.na(j)) twoway(U0[i, "x"], U0[i, "y"], sat$x[j], sat$y[j]) }

  ## satellite glyphs: a body and two solar panels, panels perpendicular to the track
  for (r in which(sat$vis)) {
    tx <- sat$tx[r]; ty <- sat$ty[r]; nn <- sqrt(tx^2 + ty^2)
    if (nn < 1e-6) { tx <- 1; ty <- 0 } else { tx <- tx / nn; ty <- ty / nn }
    nx <- -ty; ny <- tx                                            # screen normal to the track
    quad <- function(c0, hl, hw) {                                 # rectangle: half-length hl along n, half-width hw along t
      px <- c0[1] + c(-1, 1, 1, -1) * hw * tx + c(-1, -1, 1, 1) * hl * nx
      py <- c0[2] + c(-1, 1, 1, -1) * hw * ty + c(-1, -1, 1, 1) * hl * ny
      list(px, py) }
    b <- 0.022; pl <- 0.058; pw <- 0.017; gap <- 0.028
    for (sgn in c(-1, 1)) {
      cc <- c(sat$x[r] + sgn * (gap + pl) * nx, sat$y[r] + sgn * (gap + pl) * ny)
      q <- quad(cc, pl, pw); polygon(q[[1]], q[[2]], col = NA, border = ink, lwd = 0.5)
      segments(sat$x[r], sat$y[r], sat$x[r] + sgn * gap * nx, sat$y[r] + sgn * gap * ny, lwd = 0.5, col = ink) }
    q <- quad(c(sat$x[r], sat$y[r]), b, b); polygon(q[[1]], q[[2]], col = ink, border = ink)
  }
}

W <- 2.3
pdf("satellites-fig.pdf", width = W, height = W, bg = "transparent")
draw(); invisible(dev.off())
svg("satellites-fig.svg", width = W, height = W, bg = "transparent")
draw(); invisible(dev.off())
cat("wrote satellites-fig.pdf and satellites-fig.svg\n")
