test_that("cut_to_classes keeps every class from manual breaks", {
  x <- c(1, 5, 12, 18, 25, 33, 41, 58, 66, 79, 88, 95, NA)
  brks <- c(0, 15, 30, 45, 60, 75, 100)

  # Unique breaks do not trigger the "not unique" warning
  expect_no_warning(
    y <- cut_to_classes(x, manual = TRUE, manual_breaks = brks)
  )

  # Six classes from seven breaks, even though n is left at 5
  expect_equal(nlevels(y), 7)
  expect_false(anyNA(y))
  expect_equal(
    as.vector(table(y)),
    c(1, as.vector(table(cut(x, brks, include.lowest = TRUE))))
  )

  # Duplicated breaks are dropped with a warning instead of an error
  expect_warning(
    y2 <- cut_to_classes(x, manual = TRUE, manual_breaks = c(0, 30, 30, 60, 100)),
    "not unique"
  )
  expect_equal(levels(y2), c("No data", "0 ~< 30", "30 ~< 60", "60 ~< 100"))
})

test_that("ea_countries lists the euro area members from 2026", {
  # Bulgaria adopted the euro on 1 January 2026 (Eurostat aggregate EA21)
  expect_equal(nrow(ea_countries), 21)
  expect_true("BG" %in% ea_countries$code)
  expect_true(all(ea_countries$code %in% eu_countries$code))
  # Same protocol order as eu_countries
  expect_equal(
    ea_countries$code,
    eu_countries$code[eu_countries$code %in% ea_countries$code]
  )
})

test_that("harmonize_country_code only changes the country prefix", {
  codes <- c("EL", "UK", "EL30", "UKC1", "FI", "MEL", "DE_DEL1",
             "SNTL_UK", "CHUNNEL")
  expected <- c("GR", "GB", "GR30", "GBC1", "FI", "MEL", "DE_DEL1",
                "SNTL_UK", "CHUNNEL")
  expect_equal(harmonize_country_code(codes), expected)
  expect_equal(
    harmonize_country_code(factor(codes, levels = codes)),
    factor(expected, levels = expected)
  )
})
