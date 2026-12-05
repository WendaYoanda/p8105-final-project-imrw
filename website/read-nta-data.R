# Read the cleaned EDA export for each page's requested measures.
read_nta_data <- function(metric_fields) {
  data <- readr::read_csv(
    "../data/clean/nta_analysis.csv",
    col_select = dplyr::all_of(c("nta_id", "nta_name", "borough", metric_fields)),
    col_types = readr::cols(
      nta_id = readr::col_character(),
      nta_name = readr::col_character(),
      borough = readr::col_character(),
      .default = readr::col_double()
    )
  )
  readr::stop_for_problems(data)

  if (nrow(data) == 0 ||
      anyNA(data[c("nta_id", "nta_name", "borough")]) ||
      anyDuplicated(data$nta_id)) {
    stop("The cleaned data must have one row per NTA with an ID, name, and borough.")
  }

  out_of_range <- vapply(data[metric_fields], function(values) {
    any(values < 0 | values > 100, na.rm = TRUE)
  }, logical(1))
  if (any(out_of_range)) {
    stop("Expected percentages on a 0–100 scale for: ",
         paste(metric_fields[out_of_range], collapse = ", "))
  }

  data
}
