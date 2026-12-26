test_that("Variable names are labeled", {
  skip_on_cran()
  skip_if_offline()
  expect_equal(label_eurostat_vars(id = "nama_10_lp_ulc", x = "geo", lang = "en"), "Geopolitical entity (reporting)")
  expect_equal(label_eurostat_tables("nama_10_lp_ulc"), "Labour productivity and unit labour costs - annual data")

  expect_true(any(grepl(
    "_code",
    names(label_eurostat(
      get_eurostat("road_eqr_trams"),
      code = "geo"
    ))
  )))
})

test_that("Label ordering is ordered", {
  skip_on_cran()
  skip_if_offline()
  expect_equal(
    c(
      "European Union - 28 countries (2013-2020)",
      "Finland", "United States"
    ),
    levels(label_eurostat(factor(c("FI", "US", "EU28")),
      dic = "geo", eu_order = TRUE
    ))
  )
})


test_that("Countrycodes are labelled for factors", {
  skip_on_cran()
  skip_if_offline()
  expect_equal(
    levels(label_eurostat(factor(c("FI", "DE", "EU28"), c("FI", "DE", "EU28")),
      dic = "geo",
      countrycode = "country.name"
    )),
    c("Finland", "Germany", "EU28")
  )

  # sleep for a while to let the API rest
  Sys.sleep(5)
})

test_that("Countrycodes return NA for countrycode_nomatch = NA", {
  skip_on_cran()
  skip_if_offline()
  expect_equal(
    suppressWarnings(label_eurostat(c("FI", "DE", "EU28"),
      dic = "geo",
      countrycode = "country.name", countrycode_nomatch = NA
    )),
    c("Finland", "Germany", NA)
  )
})

test_that("Countrycodes use eurostat for missing", {
  skip_on_cran()
  skip_if_offline()
  expect_equal(
    suppressWarnings(label_eurostat(c("FI", "DE", "EU28"),
      dic = "geo",
      countrycode = "country.name", countrycode_nomatch = "eurostat"
    )),
    c("Finland", "Germany", "European Union - 28 countries (2013-2020)")
  )
})

test_that("custom_dic works", {
  skip_on_cran()
  skip_if_offline()
  expect_equal(
    label_eurostat(c("FI", "DE"), dic = "geo", custom_dic = c(DE = "Germany")),
    c("Finland", "Germany")
  )
})

test_that("wrong code (for this dataset) produces an error", {
  skip_on_cran()
  skip_if_offline()
  expect_error(
    label_eurostat(
      get_eurostat("road_eqr_trams"), code = "coef"
    )
  )
})

test_that("NA code (Namibia) and missing NA values are handled in label_eurostat", {
  skip_on_cran()
  skip_if_offline()

  expect_warning(
    res_char <- label_eurostat(c("FI", "NA"), dic = "citizen"),
    NA
  )
  expect_equal(res_char, c("Finland", "Namibia"))

  expect_equal(
    label_eurostat(c("fi", "na"), dic = "citizen"),
    c("Finland", "Namibia")
  )

  expect_equal(
    levels(label_eurostat(factor(c("FI", "NA")), dic = "citizen", eu_order = TRUE)),
    c("Finland", "Namibia")
  )

  expect_warning(
    res_na <- label_eurostat(c("FI", NA, "NA"), dic = "citizen"),
    NA
  )
  expect_equal(res_na, c("Finland", NA, "Namibia"))

  expect_equal(
    label_eurostat(c(NA, "fi"), dic = "citizen"),
    c(NA, "Finland")
  )

  expect_equal(
    label_eurostat(NA, dic = "citizen"),
    NA_character_
  )

  expect_equal(
    label_eurostat(factor(c("FI", NA), exclude = NULL), dic = "citizen"),
    factor(c("Finland", NA), exclude = NULL)
  )

  expect_warning(
    res_cc_na <- label_eurostat(
      c("FI", NA, "NA"),
      dic = "geo",
      countrycode = "country.name"
    ),
    NA
  )
  expect_equal(res_cc_na, c("Finland", NA, "Namibia"))

  expect_equal(
    suppressWarnings(label_eurostat(
      c("FI", NA, "EU28"),
      dic = "geo",
      countrycode = "country.name",
      countrycode_nomatch = "eurostat"
    )),
    c("Finland", NA, "European Union - 28 countries (2013-2020)")
  )

  expect_equal(
    label_eurostat(data.frame(citizen = c("FI", "NA", NA), values = 1:3)),
    tibble::tibble(citizen = c("Finland", "Namibia", NA), values = 1:3)
  )
})
