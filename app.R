#
# This is a Shiny web application. You can run the application by clicking
# the 'Run App' button above.
#
# Find out more about building applications with Shiny here:
#
#    https://shiny.posit.co/
#
library(shiny)
library(DT)
library(readxl)
library(dplyr)
library(tidyr)
library(ggplot2)
library(writexl)

bd_inicial <- read_excel("DIASPORE.xlsx") %>%
  mutate(Publication_Year = as.integer(Publication_Year))

approach_choices <- c("All", "Taxonomy" = "1", "Flora" = "2", "Ecology" = "3", "Paleolimnology/Paleoecology/Paleoclimatology/Paleoenvironmental/fossils" = "4",
                      "Forensic" = "5", "Diatomite mining" = "6", "Diatom industrial use" = "7", "Bioindicators/ Monitoring" = "8", "Animal diets" = "9",
                      "Physiology" = "10", "Archaeology" = "11", "Education/Dissemination" = "12", "Mention" = "13", "others" = "14", "Catalogues/Reference Lists" = "15")

environment_choices <- c("All", "Continental" = "C", "Transitional" = "T", "Marine" = "M", "Transitional and Marine" = "TM", "Continental and Marine" = "CM", "No apply" = "NA", "All" = "CTM")

ui <- fluidPage(
titlePanel("DIASPORE Viewer"),
sidebarLayout(
sidebarPanel(
textInput("filtro_autor", "Filter by author"),
selectInput("filtro_anho", "Filter by year", choices = c("All", sort(unique(bd_inicial$Publication_Year))), selected = "All"),
textInput("filtro_keywords", "Filter by keywords"),
selectInput("filtro_country", "Filter by country", choices = c("All", sort(unique(na.omit(bd_inicial$Country)))), selected = "All"),
selectInput("filtro_approach", "Filter by research approach", choices = approach_choices),
selectInput("filtro_env", "Filter by environment", choices = environment_choices),
downloadButton("descargar_csv", "Download CSV"),
downloadButton("descargar_excel", "Download Excel")
),
    mainPanel(
      DTOutput("tabla"),
      hr(),
      h4("Abstract of selected record"),
      hr(),
      h4("Statistics"),
      verbatimTextOutput("stats"),
      plotOutput("plot_anos"),
      plotOutput("plot_paises"),
      hr(),
      h4("Summary Tables"),
      tableOutput("table_years"),
      tableOutput("table_authors"),
      tableOutput("table_keywords"),
      tableOutput("table_countries")
    )
  )
)

server <- function(input, output, session) {
  datos_filtrados <- reactive({
    df <- bd_inicial
    if (input$filtro_autor != "") {
      df <- df %>% filter(grepl(input$filtro_autor, Author, ignore.case = TRUE))
    }
    if (input$filtro_anho != "All") {
      df <- df %>% filter(Publication_Year == as.numeric(input$filtro_anho))
    }
    if (input$filtro_keywords != "") {
      df <- df %>% filter(grepl(input$filtro_keywords, Keywords, ignore.case = TRUE))
    }
    if (input$filtro_country != "All") {
      df <- df %>% filter(Country == input$filtro_country)
    }
    if (input$filtro_approach != "All") {
      df <- df %>% filter(
        !is.na(Approach_of_study),
        Approach_of_study == match(input$filtro_approach, approach_choices) - 1
      )
    }
    if (input$filtro_env != "All") {
      df <- df %>% filter(Studied_Environment == input$filtro_env)
    }
    df
  })
  
output$tabla <- renderDT({
  df <- datos_filtrados() %>% select(-Abstract)
  datatable(df,
            selection = "single",
            options = list(
              pageLength = 10,
              drawCallback = JS("function(settings) { $('html, body').scrollTop(0); }")
            ))
})
  
observeEvent(input$tabla_rows_selected, {
  selected <- input$tabla_rows_selected
  if (length(selected)) {
    texto <- datos_filtrados()[selected, ][["Abstract"]]
    titulo <- datos_filtrados()[selected, ][["Title"]]
    showModal(modalDialog(
      title = paste("Abstract:", titulo),
      div(style = "white-space: pre-wrap;", texto),
      easyClose = TRUE,
      footer = modalButton("Close")
    ))
  }
})
  
  output$stats <- renderPrint({
    df <- datos_filtrados()
    cat("Total publications:", nrow(df), "\n")
    cat("Most frequent authors:\n")
    print(df %>% separate_rows(Author, sep = "; ") %>% count(Author, sort = TRUE) %>% head(5))
    cat("\nMost frequent keywords:\n")
    print(df %>% separate_rows(Keywords, sep = "; ") %>% count(Keywords, sort = TRUE) %>% head(5))
  })
  
  output$plot_anos <- renderPlot({
    df <- datos_filtrados() %>% count(Publication_Year)
    ggplot(df, aes(x = Publication_Year, y = n)) +
      geom_col() +
      labs(title = "Publications per year", x = "Year", y = "Count") +
      theme_minimal()
  })
  
  output$plot_paises <- renderPlot({
    df <- datos_filtrados() %>% count(Country, sort = TRUE) %>% head(10)
    ggplot(df, aes(x = reorder(Country, n), y = n)) +
      geom_col() +
      coord_flip() +
      labs(title = "Top 10 Countries", x = "Country", y = "Count") +
      theme_minimal()
  })
  
  output$table_years <- renderTable({
    datos_filtrados() %>% count(Publication_Year, sort = TRUE)
  })
  
  output$table_authors <- renderTable({
    datos_filtrados() %>% separate_rows(Author, sep = "; ") %>% count(Author, sort = TRUE) %>% head(10)
  })
  
  output$table_keywords <- renderTable({
    datos_filtrados() %>% separate_rows(Keywords, sep = "; ") %>% count(Keywords, sort = TRUE) %>% head(10)
  })
  
  output$table_countries <- renderTable({
    datos_filtrados() %>% count(Country, sort = TRUE) %>% head(10)
  })
  
  output$descargar_csv <- downloadHandler(
    filename = function() {
      paste0("filtered_data_", Sys.Date(), ".csv")
    },
    content = function(file) {
      write.csv(datos_filtrados(), file, row.names = FALSE)
    }
  )
  
  output$descargar_excel <- downloadHandler(
    filename = function() {
      paste0("filtered_data_", Sys.Date(), ".xlsx")
    },
    content = function(file) {
      write_xlsx(datos_filtrados(), file)
    }
  )
}

shinyApp(ui, server)

