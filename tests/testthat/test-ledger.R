source("R/ledger.R")

library(testthat)

test_that("parse_db_url handles standard URL", {
  cfg <- parse_db_url("postgresql://user:pass@host:5432/dbname")
  expect_equal(cfg$host, "host")
  expect_equal(cfg$port, 5432L)
  expect_equal(cfg$dbname, "dbname")
  expect_equal(cfg$user, "user")
  expect_equal(cfg$password, "pass")
})

test_that("parse_db_url defaults port when missing", {
  cfg <- parse_db_url("postgresql://user:pass@host/dbname")
  expect_equal(cfg$port, 5432L)
})

test_that("parse_args parses command and options", {
  parsed <- parse_args(c("add-event", "--scholar-name", "Ava", "--type", "checkin"))
  expect_equal(parsed$command, "add-event")
  expect_equal(parsed$options$`scholar-name`, "Ava")
  expect_equal(parsed$options$type, "checkin")
})

test_that("split_sql returns statements", {
  statements <- split_sql("SELECT 1; SELECT 2;\n")
  expect_equal(length(statements), 2)
})
