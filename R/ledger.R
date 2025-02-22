parse_db_url <- function(db_url) {
  if (is.na(db_url) || !nzchar(db_url)) {
    stop("DATABASE_URL is required.")
  }
  if (!grepl("^postgres(ql)?://", db_url)) {
    stop("DATABASE_URL must start with postgresql://")
  }

  stripped <- sub("^postgres(ql)?://", "", db_url)
  parts <- strsplit(stripped, "@", fixed = TRUE)[[1]]
  if (length(parts) != 2) {
    stop("DATABASE_URL must include credentials and host")
  }

  cred <- parts[1]
  host_db <- parts[2]

  cred_parts <- strsplit(cred, ":", fixed = TRUE)[[1]]
  user <- utils::URLdecode(cred_parts[1])
  password <- ""
  if (length(cred_parts) > 1) {
    password <- utils::URLdecode(paste(cred_parts[-1], collapse = ":"))
  }

  host_db_parts <- strsplit(host_db, "/", fixed = TRUE)[[1]]
  if (length(host_db_parts) < 2) {
    stop("DATABASE_URL must include a database name")
  }

  host_port <- host_db_parts[1]
  dbname <- host_db_parts[2]

  host_parts <- strsplit(host_port, ":", fixed = TRUE)[[1]]
  host <- host_parts[1]
  port <- 5432L
  if (length(host_parts) > 1 && nzchar(host_parts[2])) {
    port <- as.integer(host_parts[2])
  }

  list(
    host = host,
    port = port,
    dbname = dbname,
    user = user,
    password = password
  )
}

connect_db <- function() {
  db_url <- Sys.getenv("DATABASE_URL")
  cfg <- parse_db_url(db_url)
  DBI::dbConnect(
    RPostgres::Postgres(),
    host = cfg$host,
    port = cfg$port,
    dbname = cfg$dbname,
    user = cfg$user,
    password = cfg$password
  )
}

read_sql_file <- function(path) {
  if (!file.exists(path)) {
    stop(sprintf("SQL file not found: %s", path))
  }
  paste(readLines(path, warn = FALSE), collapse = "\n")
}

split_sql <- function(sql) {
  statements <- unlist(strsplit(sql, ";", fixed = TRUE))
  trimws(statements[nzchar(trimws(statements))])
}

run_sql <- function(con, sql) {
  statements <- split_sql(sql)
  for (statement in statements) {
    DBI::dbExecute(con, statement)
  }
  invisible(TRUE)
}

init_db <- function() {
  con <- connect_db()
  on.exit(DBI::dbDisconnect(con), add = TRUE)
  sql <- read_sql_file("sql/schema.sql")
  run_sql(con, sql)
}

seed_db <- function() {
  con <- connect_db()
  on.exit(DBI::dbDisconnect(con), add = TRUE)
  sql <- read_sql_file("sql/seed.sql")
  run_sql(con, sql)
}

ensure_scholar <- function(con, name, email, program) {
  existing <- DBI::dbGetQuery(
    con,
    "SELECT scholar_id FROM gs_scholar_journey_ledger.scholars WHERE email = ? LIMIT 1",
    params = list(email)
  )
  if (nrow(existing) > 0) {
    return(existing$scholar_id[1])
  }

  DBI::dbExecute(
    con,
    "INSERT INTO gs_scholar_journey_ledger.scholars (full_name, email, program) VALUES (?, ?, ?)",
    params = list(name, email, program)
  )

  inserted <- DBI::dbGetQuery(
    con,
    "SELECT scholar_id FROM gs_scholar_journey_ledger.scholars WHERE email = ? LIMIT 1",
    params = list(email)
  )
  inserted$scholar_id[1]
}

add_event <- function(name, email, program, event_type, event_date, notes) {
  con <- connect_db()
  on.exit(DBI::dbDisconnect(con), add = TRUE)

  scholar_id <- ensure_scholar(con, name, email, program)
  DBI::dbExecute(
    con,
    paste(
      "INSERT INTO gs_scholar_journey_ledger.events",
      "(scholar_id, event_type, event_date, notes)",
      "VALUES (?, ?, ?, ?)"
    ),
    params = list(scholar_id, event_type, event_date, notes)
  )
}

list_events <- function(email = NULL) {
  con <- connect_db()
  on.exit(DBI::dbDisconnect(con), add = TRUE)

  if (!is.null(email) && nzchar(email)) {
    return(DBI::dbGetQuery(
      con,
      paste(
        "SELECT s.full_name, s.email, s.program, e.event_type,",
        "e.event_date, e.notes",
        "FROM gs_scholar_journey_ledger.events e",
        "JOIN gs_scholar_journey_ledger.scholars s ON s.scholar_id = e.scholar_id",
        "WHERE s.email = ?",
        "ORDER BY e.event_date DESC"
      ),
      params = list(email)
    ))
  }

  DBI::dbGetQuery(
    con,
    paste(
      "SELECT s.full_name, s.email, s.program, e.event_type,",
      "e.event_date, e.notes",
      "FROM gs_scholar_journey_ledger.events e",
      "JOIN gs_scholar_journey_ledger.scholars s ON s.scholar_id = e.scholar_id",
      "ORDER BY e.event_date DESC"
    )
  )
}

summary_events <- function(since = NULL) {
  con <- connect_db()
  on.exit(DBI::dbDisconnect(con), add = TRUE)

  if (!is.null(since) && nzchar(since)) {
    return(DBI::dbGetQuery(
      con,
      paste(
        "SELECT e.event_type, COUNT(*) AS total",
        "FROM gs_scholar_journey_ledger.events e",
        "WHERE e.event_date >= ?",
        "GROUP BY e.event_type",
        "ORDER BY total DESC"
      ),
      params = list(since)
    ))
  }

  DBI::dbGetQuery(
    con,
    paste(
      "SELECT e.event_type, COUNT(*) AS total",
      "FROM gs_scholar_journey_ledger.events e",
      "GROUP BY e.event_type",
      "ORDER BY total DESC"
    )
  )
}

parse_args <- function(args) {
  if (length(args) == 0) {
    return(list(command = "help", options = list()))
  }
  command <- args[1]
  options <- list()
  if (length(args) > 1) {
    idx <- 2
    while (idx <= length(args)) {
      key <- args[idx]
      if (!startsWith(key, "--")) {
        stop(sprintf("Unexpected argument: %s", key))
      }
      if (idx == length(args)) {
        stop(sprintf("Missing value for %s", key))
      }
      value <- args[idx + 1]
      options[[sub("^--", "", key)]] <- value
      idx <- idx + 2
    }
  }
  list(command = command, options = options)
}

print_rows <- function(rows) {
  if (nrow(rows) == 0) {
    cat("No rows found.\n")
    return(invisible(NULL))
  }
  print(rows, row.names = FALSE)
}

print_help <- function() {
  cat(paste(
    "GroupScholar Scholar Journey Ledger\n",
    "\n",
    "Commands:\n",
    "  init-db\n",
    "  seed-db\n",
    "  add-event --scholar-name NAME --scholar-email EMAIL --program PROGRAM --type TYPE --event-date YYYY-MM-DD --notes NOTE\n",
    "  list-events [--scholar-email EMAIL]\n",
    "  summary [--since YYYY-MM-DD]\n",
    sep = ""
  ))
}
