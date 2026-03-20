# 1. LOAD TOOLS
library(shiny)
library(shinydashboard)
library(tidyverse)
library(plotly)
library(DT) # New: for professional interactive tables

# 2. DATA LOAD & CLEAN
raw_data <- read_csv("mexico_covid19.csv")
df_clean <- raw_data %>%
  janitor::clean_names() %>%
  mutate(
    fecha_def = na_if(as.character(fecha_def), "9999-99-99"),
    status = if_else(is.na(fecha_def), "Recovered/Active", "Deceased"),
    hospital_type = if_else(sector == 4, "Social Security", "Other Public/Private")
  )

# 3. UI (Wide Layout + Professional Filters)
ui <- dashboardPage(
  skin = "yellow",
  dashboardHeader(title = "Mexico COVID-19 Pro"),
  dashboardSidebar(
    sidebarMenu(
      menuItem("Executive Summary", tabName = "summary", icon = icon("dashboard")),
      menuItem("Raw Data Explorer", tabName = "data", icon = icon("table"))
    ),
    hr(),
    # PROFESSIONAL FILTERS (Sidebar)
    helpText("Global Filters", style="padding: 10px; color: white;"),
    selectInput("stateInput", "Select State:", 
                choices = c("All", unique(df_clean$entidad)), selected = "All"),
    checkboxGroupInput("statusInput", "Patient Status:", 
                       choices = unique(df_clean$status), selected = unique(df_clean$status))
  ),
  dashboardBody(
    tabItems(
      tabItem(tabName = "summary",
              fluidRow(
                valueBoxOutput("totalBox"),
                valueBoxOutput("deathBox"),
                valueBoxOutput("fatalityBox")
              ),
              fluidRow(
                box(title = "Age Density Analysis", plotlyOutput("agePlot"), width = 7, status = "primary"),
                box(title = "Analysis Breakdown", 
                    helpText("This dashboard filters automatically based on your sidebar selections."),
                    plotlyOutput("genderPlot"), width = 5)
              ),
              fluidRow(
                box(title = "Regional Distribution (Top 6)", plotlyOutput("statePlot"), width = 9, status = "warning")
              )
      ),
      tabItem(tabName = "data",
              fluidRow(
                box(title = "Interactive Data Table", DTOutput("dataTable"), width = 10)
              )
      )
    )
  )
)

# 4. SERVER (The Brain)
server <- function(input, output) {
  
  # Reactive Data: This is what makes it professional! 
  # It filters the data based on your sidebar clicks.
  filtered_df <- reactive({
    data <- df_clean
    if (input$stateInput != "All") {
      data <- data %>% filter(entidad == input$stateInput)
    }
    data <- data %>% filter(status %in% input$statusInput)
    return(data)
  })
  
  # Render KPIs
  output$totalBox <- renderValueBox({
    valueBox(nrow(filtered_df()), "Filtered Cases", icon = icon("users"), color = "teal")
  })
  
  output$deathBox <- renderValueBox({
    deaths <- sum(filtered_df()$status == "Deceased")
    valueBox(deaths, "Filtered Deaths", icon = icon("skull"), color = "maroon")
  })
  
  output$fatalityBox <- renderValueBox({
    rate <- round((sum(filtered_df()$status == "Deceased") / nrow(filtered_df())) * 100, 1)
    valueBox(paste0(rate, "%"), "Fatality Rate", icon = icon("percent"), color = "orange")
  })
  
  # Charts
  output$agePlot <- renderPlotly({
    p <- ggplot(filtered_df(), aes(x = edad, fill = status)) +
      geom_density(alpha = 0.5) + theme_minimal()
    ggplotly(p)
  })
  
  output$statePlot <- renderPlotly({
    p <- filtered_df() %>% count(entidad, sort = TRUE) %>% head(5) %>%
      ggplot(aes(x = reorder(entidad, n), y = n, fill = n)) +
      geom_col() + coord_flip() + scale_fill_gradient(low="gold", high="red") + theme_minimal()
    ggplotly(p)
  })
  
  output$genderPlot <- renderPlotly({
    p <- filtered_df() %>% count(sexo) %>%
      ggplot(aes(x = factor(sexo), y = n, fill = factor(sexo))) +
      geom_bar(stat="identity") + theme_minimal() + guides(fill=FALSE)
    ggplotly(p)
  })
  
  # Professional Data Table
  output$dataTable <- renderDT({
    datatable(filtered_df() %>% select(id, entidad, edad, status, hospital_type), 
              options = list(pageLength = 5))
  })
}

shinyApp(ui, server)