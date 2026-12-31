# ============================================================================
# SimGeom — Lois géométrique et binomiale négative
# Daniel Coulombe, Ph.D. — révision 2026
# ============================================================================

source("global.R")

css <- "
body { font-size: 17px; }
.well { font-size: 16px; }
h3 { margin-top: 10px; }
.resultat { color: #b03a2e; font-size: 30px; font-weight: bold; }
.encadre { background: #eef4ff; border-left: 5px solid #185fa5; padding: 12px 16px; margin: 10px 0; }
.avert { background: #fff6e0; border-left: 5px solid #b07a00; padding: 12px 16px; margin: 10px 0; }
details { background: #f6f6f6; padding: 8px 12px; margin: 8px 0; border-radius: 4px; }
summary { cursor: pointer; font-weight: bold; color: #185fa5; }
table.dataTable { font-size: 16px; }
"

ui <- fluidPage(
  withMathJax(),
  tags$head(tags$style(HTML(css))),
  # Titre et lien vers le manuel, à la section qui porte sur cette loi
  div(class = "titre-et-manuel",
    tags$head(tags$style(HTML("
      .titre-et-manuel { display: flex; align-items: center; justify-content: space-between; gap: 20px; }
      a.lien-manuel { display: inline-block; margin-left: auto; padding: 8px 20px !important; border: 2px solid #0d6efd; border-radius: 8px;
        background: #fff; color: #0a58ca; font-size: 19px; font-weight: 600; white-space: nowrap; text-decoration: none; }
      a.lien-manuel:hover, a.lien-manuel:focus { background: #0d6efd; color: #fff; }
      @media (max-width: 600px) { a.lien-manuel { padding: 6px 9px !important; font-size: 16px; } .titre-et-manuel { flex-wrap: wrap; row-gap: 0; } }"))),
    titlePanel("Lois géométrique et binomiale négative"),
    a("📖 Manuel", class = "lien-manuel", target = "_blank", rel = "noopener",
      title = "Ouvrir le manuel : Lois géométrique et binomiale négative",
      href = "https://dcstats.org/StatsDistProb/04-geometrique.html")
  ),

  sidebarLayout(
    sidebarPanel(width = 4,
      selectInput("type", "Variable étudiée :", choices = TYPES, selected = "geo1"),
      sliderInput("p", "Probabilité d'un succès (p) :",
                  min = 0.01, max = 0.99, step = 0.01, value = 0.25),
      conditionalPanel(
        condition = "input.type == 'bn1' || input.type == 'bn2'",
        numericInput("r", "Nombre de succès visés (r) :",
                     min = 1, max = 50, value = 3, step = 1)
      ),
      div(class = "avert",
          strong("Deux conventions. "),
          "La version I compte les ", em("épreuves"), " (le succès visé est inclus) ; ",
          "la version II compte les ", em("échecs"), " qui le précèdent. ",
          "Les fonctions R ", code("dgeom()"), " et ", code("dnbinom()"),
          " utilisent la version II."),
      hr(),
      fluidRow(
        column(7, h4("Par Daniel Coulombe, Ph.D."), p("2022, révisé en 2026")),
        column(5, tags$a(href = "https://isteah.org",
                         tags$img(src = "ISTEAH_LOGO.png", title = "ISTEAH",
                                  width = "120", height = "105")))
      )
    ),

    mainPanel(width = 8,
      tabsetPanel(id = "onglets",

        # ------------------------------------------------------------------
        tabPanel("Introduction",
          h3("Attendre un succès"),
          p("Les lois binomiale et hypergéométrique comptent les succès obtenus en un nombre ",
            "d'épreuves fixé d'avance. Les lois géométrique et binomiale négative renversent la ",
            "question : on fixe le nombre de succès recherchés, et c'est le nombre d'épreuves ",
            "nécessaires qui devient aléatoire."),
          p("Les épreuves sont indépendantes et ont toutes la même probabilité de succès ", em("p"), "."),
          div(class = "encadre",
            p(strong("Loi géométrique : "), "attendre le premier succès."),
            p("$$\\text{I : } P(X = x) = (1-p)^{x-1}p,\\ x \\ge 1 \\qquad",
              "\\text{II : } P(Y = y) = (1-p)^{y}p,\\ y \\ge 0$$"),
            p(strong("Loi binomiale négative : "), "attendre le ", em("r"), "-ième succès."),
            p("$$\\text{I : } P(X = x) = \\binom{x-1}{r-1}p^{r}(1-p)^{x-r},\\ x \\ge r$$"),
            p("$$\\text{II : } P(Y = y) = \\binom{y+r-1}{r-1}p^{r}(1-p)^{y},\\ y \\ge 0$$")
          ),
          p("Dans la version I de la binomiale négative, la dernière épreuve est forcément un ",
            "succès : les ", em("r"), " − 1 autres succès se répartissent parmi les ",
            em("y"), " − 1 épreuves précédentes, d'où le coefficient binomial."),
          h4("Les onglets"),
          tags$ul(
            tags$li(strong("Distribution"), " : la loi, ses moments et la probabilité d'un intervalle."),
            tags$li(strong("Simulation"), " : répéter l'expérience et comparer aux valeurs théoriques."),
            tags$li(strong("Absence de mémoire"), " : la propriété qui distingue la loi géométrique."),
            tags$li(strong("Exercices"), " : problèmes avec solutions.")
          )
        ),

        # ------------------------------------------------------------------
        tabPanel("Distribution",
          h4(textOutput("titre_loi")),
          plotOutput("graphe", height = "380px"),
          fluidRow(
            column(8, uiOutput("curseur_intervalle")),
            column(4, br(), div(class = "resultat", textOutput("prob_int")))
          ),
          uiOutput("calcul_intervalle"),
          fluidRow(
            column(7, uiOutput("details")),
            column(5, DTOutput("tableau"))
          )
        ),

        # ------------------------------------------------------------------
        tabPanel("Simulation",
          h4("Répéter l'expérience"),
          p("Chaque répétition enchaîne des épreuves indépendantes jusqu'au succès visé, ",
            "puis note la valeur de la variable choisie."),
          fluidRow(
            column(4, numericInput("nsim", "Nombre de répétitions :", value = 1000,
                                   min = 10, max = 100000, step = 100)),
            column(4, numericInput("graine", "Graine (0 = aléatoire) :", value = 2026,
                                   min = 0, step = 1)),
            column(4, br(), actionButton("go_sim", "Simuler", class = "btn-primary"))
          ),
          plotOutput("graphe_sim", height = "360px"),
          DTOutput("tableau_sim"),
          br(),
          div(class = "encadre",
              "Plus le nombre de répétitions est grand, plus les fréquences observées (barres) ",
              "se rapprochent des probabilités théoriques (points rouges) : c'est la loi des ",
              "grands nombres.")
        ),

        # ------------------------------------------------------------------
        tabPanel("Absence de mémoire",
          h4("La loi géométrique n'a pas de mémoire"),
          p("Soit ", em("X"), " le nombre d'épreuves jusqu'au premier succès (version I). ",
            "Si les ", em("m"), " premières épreuves ont échoué, la probabilité qu'il en faille ",
            "encore plus de ", em("k"), " est la même qu'au départ :"),
          p("$$P(X > m + k \\mid X > m) = \\frac{(1-p)^{m+k}}{(1-p)^{m}} = (1-p)^{k} = P(X > k)$$"),
          fluidRow(
            column(4, numericInput("m_mem", "Échecs déjà observés (m) :", value = 5, min = 0, max = 100)),
            column(4, numericInput("k_mem", "Épreuves supplémentaires (k) :", value = 2, min = 0, max = 100)),
            column(4, numericInput("n_mem", "Répétitions simulées :", value = 200000,
                                   min = 1000, max = 1000000, step = 10000))
          ),
          actionButton("go_mem", "Calculer et simuler", class = "btn-primary"),
          br(), br(),
          uiOutput("res_memoire"),
          plotOutput("graphe_memoire", height = "330px"),
          div(class = "avert",
              strong("L'erreur du joueur. "),
              "Après une longue série d'échecs, le succès n'est pas « dû » : les épreuves étant ",
              "indépendantes, le compteur repart à zéro. La loi binomiale négative avec ",
              em("r"), " > 1, elle, a une mémoire : les succès déjà obtenus rapprochent du but.")
        ),

        # ------------------------------------------------------------------
        tabPanel("Exercices",
          h4("Exercices"),
          p("Choisissez la version et les paramètres dans le panneau latéral, puis vérifiez ",
            "vos réponses dans l'onglet Distribution."),
          h5(strong("1. L'inspecteur agricole")),
          p("Un inspecteur visite des exploitations de café ; 25 % sont conformes aux normes de ",
            "la culture biologique, indépendamment les unes des autres."),
          tags$ol(type = "a",
            tags$li("Quelle est la probabilité que la quatrième exploitation visitée soit la première conforme ?"),
            tags$li("Combien de visites faut-il en moyenne pour trouver une exploitation conforme ?"),
            tags$li("Quelle est la probabilité qu'il faille exactement 10 visites pour en trouver 3 conformes ?")
          ),
          tags$details(tags$summary("Solution"),
            p("a) Géométrique I, ", em("p"), " = 0,25 : ",
              "$$P(X = 4) = 0{,}75^{3} \\times 0{,}25 \\approx 0{,}1055.$$",
              "En version II, c'est ", em("P"), "(", em("Y"), " = 3) : 3 échecs puis un succès."),
            p("b) ", em("E"), "(", em("X"), ") = 1/", em("p"), " = 4 visites."),
            p("c) Binomiale négative I, ", em("r"), " = 3 : ",
              "$$P(X = 10) = \\binom{9}{2}0{,}25^{3}\\,0{,}75^{7} \\approx 0{,}0751.$$")),

          h5(strong("2. En attendant le 6")),
          p("On lance un dé équilibré jusqu'à obtenir un 6."),
          tags$ol(type = "a",
            tags$li("Quelle est la probabilité que le premier 6 apparaisse au troisième lancer ?"),
            tags$li("Quelle est la probabilité qu'il faille plus de 10 lancers ?")),
          tags$details(tags$summary("Solution"),
            p("a) ", em("p"), " = 1/6 ≈ 0,17 (le curseur arrondit) : ",
              "$$(5/6)^{2}\\times 1/6 \\approx 0{,}116.$$"),
            p("b) Il faut plus de 10 lancers si les 10 premiers échouent : ",
              "$$(5/6)^{10} \\approx 0{,}162.$$",
              "Dans l'onglet Distribution (Géométrique I), sélectionnez l'intervalle de 11 jusqu'au maximum.")),

          h5(strong("3. Le sondeur")),
          p("Un sondeur doit obtenir 5 entrevues ; 20 % des personnes appelées acceptent de répondre."),
          tags$ol(type = "a",
            tags$li("Quels sont le nombre moyen d'appels nécessaires et son écart-type ?"),
            tags$li("Quelle est la probabilité qu'il obtienne sa cinquième entrevue exactement au 25e appel ?"),
            tags$li("Après 10 appels sans réponse positive, combien d'appels supplémentaires faut-il en moyenne pour obtenir la première entrevue ?")),
          tags$details(tags$summary("Solution"),
            p("a) Binomiale négative I, ", em("r"), " = 5, ", em("p"), " = 0,2 : ",
              em("E"), " = 5/0,2 = 25 appels ; écart-type ",
              "$$\\sqrt{5 \\times 0{,}8}/0{,}2 = 10 \\text{ appels}.$$"),
            p("b) $$P(X = 25) = \\binom{24}{4}0{,}2^{5}\\,0{,}8^{20} \\approx 0{,}0392.$$"),
            p("c) Par l'absence de mémoire de la loi géométrique, les 10 échecs passés ne changent ",
              "rien : il faut encore, en moyenne, 1/0,2 = 5 appels.")),

          h5(strong("4. Réflexion")),
          p("Dans l'onglet Distribution, comparez la forme de la loi géométrique et celle de la ",
            "binomiale négative avec ", em("r"), " = 5 pour ", em("p"), " = 0,25. Pourquoi la ",
            "première est-elle toujours décroissante, alors que la seconde atteint un maximum ?"),
          tags$details(tags$summary("Solution"),
            p("Pour la loi géométrique, chaque valeur supplémentaire exige un échec de plus : ",
              "la probabilité est multipliée par 1 − ", em("p"), " < 1, elle ne peut que diminuer. ",
              "Pour la binomiale négative, il faut accumuler ", em("r"), " succès : les toutes ",
              "petites valeurs sont improbables (il faudrait réussir presque chaque épreuve), ",
              "d'où un maximum, suivi d'une longue queue à droite."))
        )
      )
    )
  )
)

# ============================================================================
server <- function(input, output, session) {

  r_val <- reactive({
    r <- suppressWarnings(as.integer(input$r))
    if (is.na(r) || r < 1) 1L else min(r, 50L)
  })

  dist <- reactive(loi(input$type, input$p, r_val()))

  output$titre_loi <- renderText({
    nom <- names(TYPES)[TYPES == input$type]
    if (input$type %in% c("bn1", "bn2"))
      paste0(nom, " (r = ", r_val(), ", p = ", fr(input$p, 2), ")")
    else paste0(nom, " (p = ", fr(input$p, 2), ")")
  })

  output$curseur_intervalle <- renderUI({
    d <- dist()
    sliderInput("ll", "Intervalle étudié : P(a ≤ X ≤ b)",
                min = min(d$x), max = max(d$x), step = 1,
                value = c(min(d$x), max(d$x)), width = "100%")
  })

  bornes <- reactive({
    d <- dist()
    if (is.null(input$ll)) c(min(d$x), max(d$x))
    else pmin(pmax(input$ll, min(d$x)), max(d$x))
  })

  pint <- reactive({
    b <- bornes()
    prob_intervalle(input$type, input$p, r_val(), b[1], b[2])
  })

  output$prob_int <- renderText(paste("=", fr(pint(), 4)))

  output$calcul_intervalle <- renderUI({
    b <- bornes(); d <- decalage(input$type, r_val())
    fn <- if (input$type %in% c("geo1", "geo2")) "pgeom" else "pnbinom"
    arg <- if (input$type %in% c("geo1", "geo2")) sprintf("prob = %s", input$p)
           else sprintf("size = %d, prob = %s", r_val(), input$p)
    txt <- if (b[1] - 1 - d < 0)
      sprintf("%s(%d, %s)", fn, b[2] - d, arg)
    else
      sprintf("%s(%d, %s) - %s(%d, %s)", fn, b[2] - d, arg, fn, b[1] - 1 - d, arg)
    p(style = "color:#555;",
      sprintf("P(%d ≤ X ≤ %d), calcul exact. Équivalent R : ", b[1], b[2]), code(txt))
  })

  output$graphe <- renderPlot({
    d <- dist(); b <- bornes(); m <- moments_loi(input$type, input$p, r_val())
    d$zone <- ifelse(d$x >= b[1] & d$x <= b[2], "Intervalle", "Hors intervalle")
    ggplot(d, aes(x, prob, fill = zone)) +
      geom_col(width = 0.7) +
      geom_vline(xintercept = m$esperance, linetype = "dashed", colour = "#185fa5", linewidth = 1) +
      annotate("label", x = m$esperance, y = max(d$prob) * 1.05,
               label = paste0("E = ", fr(m$esperance, 2)), size = 5.5, colour = "#185fa5") +
      scale_fill_manual(values = c("Intervalle" = "#c0392b", "Hors intervalle" = "grey65"),
                        guide = "none") +
      labs(x = etiquette_x(input$type, r_val()), y = "Probabilité") +
      theme_minimal(base_size = 17)
  })

  output$details <- renderUI({
    m <- moments_loi(input$type, input$p, r_val())
    rtxt <- if (input$type %in% c("bn1", "bn2")) paste0(", r = ", r_val()) else ""
    withMathJax(
      div(class = "encadre",
        h4("Fonction de masse"),
        p(paste0("$$", formule_masse(input$type), "$$")),
        h4(paste0("Caractéristiques (p = ", fr(input$p, 2), rtxt, ")")),
        tags$table(class = "table table-condensed", style = "font-size:16px;",
          tags$tr(tags$td(paste0("Espérance : \\(", formule_esperance(input$type), "\\)")),
                  tags$td(strong(fr(m$esperance, 3)))),
          tags$tr(tags$td("Variance : \\(r(1-p)/p^2\\)"), tags$td(strong(fr(m$variance, 3)))),
          tags$tr(tags$td("Écart-type"), tags$td(strong(fr(m$ecart, 3)))),
          tags$tr(tags$td("Mode"), tags$td(strong(m$mode))),
          tags$tr(tags$td("Asymétrie : \\((2-p)/\\sqrt{r(1-p)}\\)"), tags$td(strong(fr(m$asymetrie, 3)))),
          tags$tr(tags$td("Excès de voussure : \\(6/r + p^2/[r(1-p)]\\)"), tags$td(strong(fr(m$exces_kurt, 3))))
        ),
        if (input$type %in% c("geo1", "geo2"))
          p(style = "color:#555;", "Pour la loi géométrique, r = 1 dans ces formules."),
        p(style = "color:#555;",
          "Les versions I et II ont la même variance : décaler une variable ne change pas sa dispersion.")
      )
    )
  })

  output$tableau <- renderDT({
    d <- dist()
    tb <- data.frame(x = d$x, `P(X = x)` = fr(d$prob, 5), `P(X ≤ x)` = fr(d$cum, 5),
                     check.names = FALSE)
    names(tb)[1] <- if (est_version_I(input$type)) "Épreuves" else "Échecs"
    datatable(tb, rownames = FALSE, class = "cell-border stripe",
              options = list(dom = "tp", pageLength = 12, ordering = FALSE, language = DT_FR,
                             columnDefs = list(list(className = "dt-right", targets = 1:2))))
  })

  # --- Simulation --------------------------------------------------------
  sim <- eventReactive(input$go_sim, {
    n <- max(10, min(100000, as.integer(input$nsim)))
    if (!is.na(input$graine) && input$graine > 0) set.seed(input$graine)
    list(x = simuler(input$type, input$p, r_val(), n),
         type = input$type, p = input$p, r = r_val(), n = n)
  }, ignoreNULL = FALSE)

  output$graphe_sim <- renderPlot({
    s <- sim(); d <- loi(s$type, s$p, s$r)
    obs <- as.data.frame(table(factor(s$x, levels = d$x)))
    obs$x <- d$x; obs$freq <- obs$Freq / s$n
    ggplot(obs, aes(x, freq)) +
      geom_col(fill = "#185fa5", alpha = 0.6, width = 0.8) +
      geom_point(data = d, aes(x, prob), colour = "#c0392b", size = 2.5) +
      labs(x = etiquette_x(s$type, s$r), y = "Fréquence relative",
           title = paste(format(s$n, big.mark = " ", scientific = FALSE), "répétitions simulées"),
           subtitle = "Barres : fréquences observées    Points rouges : probabilités théoriques") +
      theme_minimal(base_size = 17)
  })

  output$tableau_sim <- renderDT({
    s <- sim(); m <- moments_loi(s$type, s$p, s$r)
    tb <- data.frame(
      Indice = c("Moyenne", "Variance", "Écart-type", "Minimum", "Maximum"),
      `Valeur théorique` = c(fr(m$esperance, 3), fr(m$variance, 3), fr(m$ecart, 3),
                             as.character(decalage(s$type, s$r)), "aucune borne"),
      `Valeur observée` = c(fr(mean(s$x), 3), fr(var(s$x), 3), fr(sd(s$x), 3),
                            as.character(min(s$x)), as.character(max(s$x))),
      check.names = FALSE)
    datatable(tb, rownames = FALSE, class = "cell-border stripe",
              options = list(dom = "t", ordering = FALSE, language = DT_FR))
  })

  # --- Absence de mémoire -------------------------------------------------
  memo <- eventReactive(input$go_mem, {
    m <- max(0, as.integer(input$m_mem)); k <- max(0, as.integer(input$k_mem))
    n <- max(1000, min(1000000, as.integer(input$n_mem))); p <- input$p
    set.seed(2026)
    x <- rgeom(n, p) + 1                       # version I
    survivants <- x[x > m]
    list(m = m, k = k, p = p, n = n, nsurv = length(survivants),
         theo = (1 - p)^k,
         sim_init = mean(x > k),
         sim_cond = if (length(survivants)) mean(survivants > m + k) else NA,
         x = x)
  }, ignoreNULL = FALSE)

  output$res_memoire <- renderUI({
    r <- memo()
    div(class = "encadre",
      p(HTML(sprintf("Avec p = %s : P(X &gt; %d) = (1 − p)<sup>%d</sup> = %s.", fr(r$p, 2), r$k, r$k, fr(r$theo, 4)))),
      tags$table(class = "table table-condensed", style = "font-size:16px;",
        tags$tr(tags$th(""), tags$th("Théorique"), tags$th("Simulé")),
        tags$tr(tags$td(sprintf("P(X > %d)", r$k)), tags$td(fr(r$theo, 4)), tags$td(fr(r$sim_init, 4))),
        tags$tr(tags$td(sprintf("P(X > %d | X > %d)", r$m + r$k, r$m)), tags$td(fr(r$theo, 4)),
                tags$td(if (is.na(r$sim_cond)) "aucun cas" else fr(r$sim_cond, 4)))
      ),
      p(style = "color:#555;",
        sprintf("La probabilité conditionnelle est estimée sur les %s répétitions (parmi %s) dont les %d premières épreuves ont échoué.",
                format(r$nsurv, big.mark = " ", scientific = FALSE),
                format(r$n, big.mark = " ", scientific = FALSE), r$m))
    )
  })

  output$graphe_memoire <- renderPlot({
    r <- memo()
    kk <- 0:15
    df <- rbind(
      data.frame(k = kk, prob = (1 - r$p)^kk, courbe = "Au départ : P(X > k)"),
      data.frame(k = kk, prob = sapply(kk, function(j) {
        s <- r$x[r$x > r$m]; if (!length(s)) NA else mean(s > r$m + j) }),
        courbe = sprintf("Après %d échecs (simulé) : P(X > %d + k | X > %d)", r$m, r$m, r$m)))
    ggplot(df, aes(k, prob, colour = courbe, shape = courbe, linetype = courbe)) +
      geom_line(linewidth = 1.2) + geom_point(size = 3.5) +
      scale_colour_manual(values = c("#185fa5", "#c0392b")) +
      labs(x = "Nombre d'épreuves supplémentaires (k)", y = "Probabilité",
           colour = NULL, shape = NULL, linetype = NULL,
           subtitle = "Les deux courbes se superposent : le passé ne change rien.") +
      theme_minimal(base_size = 16) + theme(legend.position = "bottom", legend.direction = "vertical")
  })
}

shinyApp(ui = ui, server = server)
