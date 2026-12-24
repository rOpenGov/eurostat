test_that("Get json data", {
  skip_on_cran()
  skip_if_offline()
  expect_named(
    get_eurostat_json("nama_10_gdp", 
                      filters = list(
                        geo = "FI",
                        na_item = "B1GQ",
                        unit = "CLV_I10")),
    c("geo", "unit", "na_item", "time", "values", "freq"),
    ignore.order = TRUE
  )
  
  # Unsupported language code used. Using the default language: "en"
  expect_message(
    get_eurostat_json("nama_10_gdp", 
                      filters = list(
                        geo = "FI",
                        na_item = "B1GQ",
                        unit = "CLV_I10"),
                      lang = "FI",
                      type = "label")
  )
  
  # Using the default language: "en"
  expect_message(
    get_eurostat_json("nama_10_gdp", 
                      filters = list(
                        geo = "FI",
                        na_item = "B1GQ",
                        unit = "CLV_I10"),
                      lang = NULL,
                      type = "both")
  )
  
  # Error message
  expect_error(
    get_eurostat_json("invalid_id")
  )
  
  # sleep for a while to let the API rest
  Sys.sleep(5)
})

test_that("get_eurostat_json sends one request through the proxy", {
  body <- paste0(
    '{"version":"2.0","class":"dataset","id":["geo","time"],"size":[1,1],',
    '"dimension":{"geo":{"category":{"index":{"AT":0},"label":{"AT":"Austria"}}},',
    '"time":{"category":{"index":{"2020":0},"label":{"2020":"2020"}}}},',
    '"value":{"0":8901064}}'
  )
  requests <- list()
  httr2::local_mocked_responses(function(req) {
    requests[[length(requests) + 1]] <<- req
    httr2::response(
      status_code = 200,
      headers = list(`Content-Type` = "application/json"),
      body = charToRaw(body)
    )
  })
  local_mocked_bindings(check_access_to_data = function() TRUE)

  x <- get_eurostat_json("tps00001", filters = list(geo = "AT"),
                         proxy = TRUE, url = "proxy.example.org",
                         port = 8080, username = "user",
                         password = "secret")

  expect_equal(x$values, 8901064)
  expect_length(requests, 1)
  expect_equal(requests[[1]]$options$proxy, "proxy.example.org")
  expect_equal(requests[[1]]$options$proxyport, 8080)
  expect_equal(requests[[1]]$options$proxyuserpwd, "user:secret")
})
