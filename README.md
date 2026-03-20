Mexico COVID-19 Clinical Outcomes Dashboard
 Project Overview

This interactive web application, built with R and Shiny, provides a high-level clinical analysis of over 260,000 COVID-19 patient records in Mexico. The dashboard is designed to help health professionals and researchers visualize mortality trends, age distribution, and regional hotspots in a single, responsive view.
 Key Features

    Executive KPI Tiles: Instant tracking of total filtered cases, total deaths, and the overall Case Fatality Rate (CFR).

    Age Density Analysis: Interactive probability density plots showing the age distribution of recovered vs. deceased patients.

    Dynamic Regional Ranking: A "Top 5 States" breakdown that automatically updates based on user filters.

    Professional Data Explorer: A searchable, paginated table (using the DT package) for granular record-level inspection.

 Technical Stack

    Framework: Shiny, Shinydashboard

    Data Processing: Tidyverse (dplyr, ggplot2)

    Interactivity: Plotly (for hover-over chart data)

    UI/UX: Custom "Yellow/Orange" skin with a wide-layout grid system.
