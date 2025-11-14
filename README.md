# 📚 AppDiaspore: Interactive Bibliographic Explorer for Diatom Research

**AppDiaspore** is an R Shiny application that provides an interactive interface to explore, filter, and visualize a curated database of diatom-related publications from Spanish-speaking countries (1780–2024). It is part of the DIASPORE project and was developed to enhance accessibility and reuse of regional and often overlooked literature.

## 🌐 Try it online

🖥 Launch the app here: [https://diaspore.shinyapps.io/appdiaspore/](https://diaspore.shinyapps.io/appdiaspore/)

---

## 🚀 Features

- Filter publications by:
  - Author
  - Year
  - Country
  - Research approach
  - Studied environment
  - Keywords
- Dynamic visualizations (e.g., publications per year, top countries)
- Interactive summary tables (authors, keywords, countries)
- **Click on a row to view the abstract in a popup modal**
- Export filtered data to CSV or Excel

---

## 📁 File structure

SeekCiteR/
├── app.R # Main Shiny app
├── DIASPORE.xlsx # Bibliographic dataset
├── README.md
├── LICENSE

---

## ▶ How to run locally

1. Clone or download this repository.
2. Open RStudio and set working directory to the folder.
3. Run:

```r
shiny::runApp()

Make sure the following packages are installed:

install.packages(c("shiny", "DT", "readxl", "dplyr", "tidyr", "ggplot2", "writexl"))

📜 License

This project is licensed under the MIT License
.

📌 Citation and acknowledgment

If you use this tool or the underlying dataset in your work, please cite the corresponding data paper (once published). You may also acknowledge the DIASPORE collaboration and this GitHub repository.

✉ Contact

For questions, feedback or contributions:
Manel Leira – [manel.leira@usc.gal]
GitHub: github.com/manel-leira
