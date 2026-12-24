test_that("get_eurostat_link pairs JSON-stat values with the right dimensions", {
  skip_on_cran()
  skip_if_offline()

  link <- paste0(
    "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/",
    "data/tps00001?format=JSON&lang=en&geo=AT&geo=DE"
  )
  from_link <- get_eurostat_link(link, verbose = FALSE)

  expect_named(from_link, c("freq", "indic_de", "geo", "time", "value"))

  # Reference: the same query through get_eurostat_json()
  from_json <- get_eurostat_json(
    "tps00001",
    filters = list(geo = c("AT", "DE"))
  )
  both <- merge(from_link, from_json, by = c("freq", "indic_de", "geo", "time"))

  expect_equal(nrow(both), nrow(from_link))
  expect_equal(both$value, both$values)

  # Austria has fewer than 10 million inhabitants in every year
  expect_true(all(from_link$value[from_link$geo == "AT"] < 1e7, na.rm = TRUE))
})
