#!/usr/bin/env Rscript

suppressPackageStartupMessages({
  library(DBI)
  library(RPostgres)
})

source("R/ledger.R")

args <- commandArgs(trailingOnly = TRUE)
parsed <- parse_args(args)
command <- parsed$command
options <- parsed$options

if (command == "help") {
  print_help()
  quit(status = 0)
}

if (command == "init-db") {
  init_db()
  cat("Schema initialized.\n")
  quit(status = 0)
}

if (command == "seed-db") {
  seed_db()
  cat("Seed data inserted.\n")
  quit(status = 0)
}

if (command == "add-event") {
  required <- c("scholar-name", "scholar-email", "program", "type", "event-date", "notes")
  missing <- required[!required %in% names(options)]
  if (length(missing) > 0) {
    stop(sprintf("Missing required options: %s", paste(missing, collapse = ", ")))
  }
  add_event(
    name = options[["scholar-name"]],
    email = options[["scholar-email"]],
    program = options[["program"]],
    event_type = options[["type"]],
    event_date = options[["event-date"]],
    notes = options[["notes"]]
  )
  cat("Event added.\n")
  quit(status = 0)
}

if (command == "list-events") {
  email <- options[["scholar-email"]]
  rows <- list_events(email = email)
  print_rows(rows)
  quit(status = 0)
}

if (command == "summary") {
  since <- options[["since"]]
  rows <- summary_events(since = since)
  print_rows(rows)
  quit(status = 0)
}

print_help()
quit(status = 1)
