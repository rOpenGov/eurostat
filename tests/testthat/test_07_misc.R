test_that("Dic downloading works", {
  skip_on_cran()
  skip_if_offline()
  expect_warning(get_eurostat_dic("na_item"), NA)
})

test_that("Factors are retained in data.frame", {
  skip_on_cran()
  skip_if_offline()
  y <- label_eurostat(data.frame(unit = factor("EUR")))
  expect_s3_class(y$unit, "factor")
})

test_that("Duplicated gives an error", {
  skip_on_cran()
  skip_if_offline()
  expect_error(label_eurostat(x = factor(c("P5G", "P5")), dic = "na_item"))
})

test_that("Duplicated with fix_duplicated does not give an error", {
  skip_on_cran()
  skip_if_offline()
  expect_match(as.character(
    label_eurostat(
      x = factor(c("P5G", "P5")), dic = "na_item",
      fix_duplicated = TRUE
    )
  ), "P5", all = TRUE)
})

test_that("cut_to_classes works", {
  skip_on_cran()
  skip_if_offline()
  dataset <- get_eurostat(
    "nama_10_lp_ulc", 
    filters = list(
      geo = c("AT", "DK", "BG"),
      unit = "EUR",
      na_item = "D1_SAL_HW"))
  dataset <- na.omit(dataset)
  
  expect_visible(cut_to_classes(dataset$values))
})
test_that("eurotime2date and eurotime2num handle mixed frequencies (#314)", {
  x <- c("2019", "2019-Q1", "2019-Q2", "2019-Q3", "2019-Q4", "2020")
  expect_equal(
    eurotime2date(x),
    as.Date(c("2019-01-01", "2019-01-01", "2019-04-01",
              "2019-07-01", "2019-10-01", "2020-01-01"))
  )
  expect_equal(
    eurotime2date(x, last = TRUE),
    as.Date(c("2019-12-31", "2019-03-31", "2019-06-30",
              "2019-09-30", "2019-12-31", "2020-12-31"))
  )
  expect_equal(eurotime2num(x), c(2019, 2019, 2019.25, 2019.5, 2019.75, 2020))
  m <- c("2019-12", "2020-Q1", "2020-01")
  expect_equal(eurotime2date(m), as.Date(c("2019-12-01", "2020-01-01", "2020-01-01")))
  expect_equal(eurotime2num(m), c(2019 + 11 / 12, 2020, 2020))
  # a single frequency is converted as before
  expect_equal(eurotime2date(c("2019-Q2", "2019-Q3")), as.Date(c("2019-04-01", "2019-07-01")))
})
