# A minimal Shiny app: a histogram of the built-in Old Faithful dataset with
# a slider for the bin count. `faithful` ships with R, so there is no data
# file to mount or download.
library(shiny)

ui <- fluidPage(
  titlePanel("Old Faithful eruptions"),
  sidebarLayout(
    sidebarPanel(
      sliderInput("bins", "Number of bins", min = 5, max = 50, value = 20)
    ),
    mainPanel(
      plotOutput("histogram")
    )
  )
)

server <- function(input, output) {
  output$histogram <- renderPlot({
    breaks <- seq(
      min(faithful$waiting),
      max(faithful$waiting),
      length.out = input$bins + 1
    )
    hist(
      faithful$waiting,
      breaks = breaks,
      col = "#7dd3fc",
      border = "white",
      main = NULL,
      xlab = "Waiting time between eruptions (minutes)"
    )
  })
}

shinyApp(ui, server)
