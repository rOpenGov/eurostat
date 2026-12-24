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

test_that("get_eurostat_link reads TSV links with several query parameters", {
  skip_on_cran()
  skip_if_offline()

  base <- paste0(
    "https://ec.europa.eu/eurostat/api/dissemination/sdmx/2.1/",
    "data/tps00001/A.JAN.AT+DE"
  )
  plain <- get_eurostat_link(paste0(base, "?format=TSV"), verbose = FALSE)
  uncompressed <- get_eurostat_link(
    paste0(base, "?format=TSV&compressed=false"),
    verbose = FALSE
  )
  compressed <- get_eurostat_link(
    paste0(base, "?format=TSV&compressed=true"),
    verbose = FALSE
  )

  expect_equal(uncompressed, plain)
  expect_equal(compressed, plain)
  expect_equal(nrow(plain), 2)
})
