test_that("get_eurostat_local reads an SDMX-CSV file", {
  file <- file.path(tempdir(), "estat_tps00001_en.csv")
  on.exit(unlink(file))
  writeLines(c(
    "DATAFLOW,LAST UPDATE,freq,indic_de,geo,TIME_PERIOD,OBS_VALUE,OBS_FLAG,CONF_STATUS",
    "ESTAT:TPS00001(1.0),27/10/26 23:00:00,A,JAN,AD,2016,71732,,",
    "ESTAT:TPS00001(1.0),27/10/26 23:00:00,A,JAN,AD,2018,74794,e,",
    "ESTAT:TPS00001(1.0),27/10/26 23:00:00,A,JAN,AL,2016,2886026,,"
  ), file)

  x <- get_eurostat_local(file)
  expect_s3_class(x, "tbl_df")
  expect_equal(nrow(x), 3)
  expect_equal(x$OBS_VALUE, c(71732, 74794, 2886026))
  expect_equal(x$TIME_PERIOD, as.Date(c("2016-01-01", "2018-01-01", "2016-01-01")))
  expect_false("OBS_FLAG" %in% names(x))

  flags <- get_eurostat_local(file, keepFlags = TRUE, time_format = "raw")
  expect_equal(flags$OBS_FLAG, c(NA, "e", NA))
  expect_equal(flags$TIME_PERIOD, c("2016", "2018", "2016"))
})
