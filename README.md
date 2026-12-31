# SimGeom — Distributions géométriques et binomiales négatives

**Compter les échecs avant un succès, ou les essais nécessaires pour obtenir n succès : quatre distributions discrètes à explorer.**

SimGeom est une application pédagogique **R/Shiny**, en français. On choisit la distribution et ses paramètres; l'application affiche la distribution en diagramme en barres, ses caractéristiques et le tableau complet des valeurs et des probabilités, et calcule la probabilité d'un intervalle P(x ≤ X ≤ y).

- [Utiliser l'application en ligne](https://shiny.dcstats.org/SimGeom/)

## Les quatre distributions

| Distribution | Variable aléatoire | Paramètres |
| --- | --- | --- |
| Géométrique I | Nombre d'échecs avant le premier succès | p |
| Géométrique II | Nombre d'essais jusqu'au premier succès | p |
| Binomiale négative I | Nombre d'échecs avant le n-ième succès | p, n |
| Binomiale négative II | Nombre d'essais jusqu'au n-ième succès | p, n |

## Exécuter l'application localement

```r
install.packages(c("shiny", "DT", "kableExtra"))
shiny::runApp("SimGeom")
```

## Licence

Code de l’application : GPL-3.0. Voir le fichier `LICENSE`.

## Auteur

Daniel Coulombe, Ph.D. — <https://dcstats.org>
