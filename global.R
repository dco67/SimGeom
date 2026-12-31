# Virgule décimale dans les graphiques, sans toucher aux curseurs de Shiny
# (sliderInput formate ses valeurs avec format(), qui suit l'option OutDec).
renderPlot <- function(expr, ..., env = parent.frame(), quoted = FALSE) {
  if (!quoted) expr <- substitute(expr)
  expr <- bquote({
    .op <- options(OutDec = ","); on.exit(options(.op), add = TRUE)
    .p <- .(expr)
    if (inherits(.p, c("ggplot", "grob", "gtable", "recordedplot"))) print(.p)
    invisible(NULL)
  })
  shiny::renderPlot(expr, ..., env = env, quoted = TRUE)
}
# ============================================================================
# SimGeom — Lois géométrique et binomiale négative
# global.R : bibliothèques et moteur de calcul
#
# Conventions (identiques au manuel « Comprendre les distributions ») :
#   Version I  : nombre d'ÉPREUVES nécessaires (le succès visé est compté)
#   Version II : nombre d'ÉCHECS qui précèdent le succès visé
#   Les fonctions R dgeom(), dnbinom(), ... utilisent la version II.
# ============================================================================

library(shiny)
library(DT)
library(ggplot2)

TYPES <- c(
  "Géométrique I : épreuves jusqu'au 1er succès"      = "geo1",
  "Géométrique II : échecs avant le 1er succès"        = "geo2",
  "Binomiale négative I : épreuves jusqu'au r-ième succès" = "bn1",
  "Binomiale négative II : échecs avant le r-ième succès"  = "bn2"
)

# Nombre de succès visés (1 pour les lois géométriques)
r_effectif <- function(type, r) if (type %in% c("geo1", "geo2")) 1L else as.integer(r)

# Décalage entre la version I (épreuves) et la version II (échecs) : X_I = X_II + r
decalage <- function(type, r) if (type %in% c("geo1", "bn1")) r_effectif(type, r) else 0L

est_version_I <- function(type) type %in% c("geo1", "bn1")

# Loi complète, tronquée lorsque la probabilité cumulée atteint 0,9999
loi <- function(type, p, r) {
  rr <- r_effectif(type, r)
  d  <- decalage(type, r)
  kmax <- qnbinom(0.9999, size = rr, prob = p)
  k  <- 0:kmax                                  # nombre d'échecs
  data.frame(
    x    = k + d,                               # valeur de la variable affichée
    prob = dnbinom(k, size = rr, prob = p),
    cum  = pnbinom(k, size = rr, prob = p)
  )
}

# P(a <= X <= b), calcul exact
prob_intervalle <- function(type, p, r, a, b) {
  rr <- r_effectif(type, r); d <- decalage(type, r)
  a <- max(a, d); if (b < a) return(0)
  pnbinom(b - d, size = rr, prob = p) - pnbinom(a - 1 - d, size = rr, prob = p)
}

# Moments théoriques
moments_loi <- function(type, p, r) {
  rr <- r_effectif(type, r)
  esp_echecs <- rr * (1 - p) / p
  list(
    esperance = if (est_version_I(type)) rr / p else esp_echecs,
    variance  = rr * (1 - p) / p^2,
    ecart     = sqrt(rr * (1 - p)) / p,
    asymetrie = (2 - p) / sqrt(rr * (1 - p)),
    exces_kurt = 6 / rr + p^2 / (rr * (1 - p)),
    mode      = mode_txt(type, p, r)
  )
}

# Mode (deux modes lorsque (r - 1)(1 - p)/p est un entier positif)
mode_txt <- function(type, p, r) {
  rr <- r_effectif(type, r); d <- decalage(type, r)
  v <- (rr - 1) * (1 - p) / p
  if (rr > 1 && v >= 1 && abs(v - round(v)) < 1e-9)
    paste(round(v) - 1 + d, "et", round(v) + d)
  else as.character(floor(v + 1e-12) + d)
}

# Options françaises des tableaux DT
DT_FR <- list(paginate = list(previous = "Précédent", "next" = "Suivant"),
              info = "Lignes _START_ à _END_ sur _TOTAL_", search = "Rechercher :",
              lengthMenu = "Afficher _MENU_ lignes", emptyTable = "Aucune donnée")

# Formule de la fonction de masse (LaTeX pour MathJax)
formule_masse <- function(type) {
  switch(type,
    geo1 = "P(X = x) = (1-p)^{x-1}\\,p, \\qquad x = 1, 2, 3, \\ldots",
    geo2 = "P(Y = y) = (1-p)^{y}\\,p, \\qquad y = 0, 1, 2, \\ldots",
    bn1  = "\\begin{array}{c} P(X = x) = \\displaystyle\\binom{x-1}{r-1}\\,p^{r}\\,(1-p)^{x-r}, \\\\ x = r, r+1, \\ldots \\end{array}",
    bn2  = "\\begin{array}{c} P(Y = y) = \\displaystyle\\binom{y+r-1}{r-1}\\,p^{r}\\,(1-p)^{y}, \\\\ y = 0, 1, 2, \\ldots \\end{array}")
}

formule_esperance <- function(type) {
  switch(type,
    geo1 = "E = \\dfrac{1}{p}", geo2 = "E = \\dfrac{1-p}{p}",
    bn1  = "E = \\dfrac{r}{p}",  bn2  = "E = \\dfrac{r(1-p)}{p}")
}

etiquette_x <- function(type, r) {
  switch(type,
    geo1 = "Nombre d'épreuves jusqu'au premier succès (inclus)",
    geo2 = "Nombre d'échecs avant le premier succès",
    bn1  = paste0("Nombre d'épreuves jusqu'au ", r, "e succès (inclus)"),
    bn2  = paste0("Nombre d'échecs avant le ", r, "e succès"))
}

# Fonction R équivalente (version II), pour information
commande_r <- function(type, p, r, x) {
  rr <- r_effectif(type, r); d <- decalage(type, r)
  if (type %in% c("geo1", "geo2"))
    sprintf("dgeom(%d, prob = %s)", x - d, as.character(p))
  else
    sprintf("dnbinom(%d, size = %d, prob = %s)", x - d, rr, as.character(p))
}

# Simulation : nombre d'échecs avant le r-ième succès, puis décalage
simuler <- function(type, p, r, n) {
  rnbinom(n, size = r_effectif(type, r), prob = p) + decalage(type, r)
}

# Format français
fr <- function(x, d = 4) formatC(x, format = "f", digits = d, decimal.mark = ",")
