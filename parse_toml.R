#!/usr/bin/env Rscript
f_text <- file("stdin")
lines <- suppressWarnings(readLines(f_text))
txt <- paste0(lines, collapse = "\n")

parsed <- tryCatch(
  rtoml::parse_toml(txt),
  error = function(e) {
      quit(status = 1)
  }
)

is.rtoml_datetime <- function(x) inherits(x, "rtoml_datetime")
is.rtoml_local_datetime <- function(x) inherits(x, "rtoml_local_datetime")
is.rtoml_local_date <- function(x) inherits(x, "rtoml_local_date")
is.rtoml_time <- function(x) inherits(x, "rtoml_time")

as.character.rtoml_datetime <- function(x) {
  out <- sprintf("%04d-%02d-%02dT%02d:%02d:%02d", x[[1]], x[[2]], x[[3]], x[[4]], x[[5]], x[[6]])

  if (x[[7]] != 0) {
    usec <- substr(sprintf("%.6f", x[[7]] / 1e6), 2, 8)
    out <- paste0(out, usec)
  }

  offst_sgn <- sign(x[[8]])
  offst_sgn_chr <- if (offst_sgn == -1) "-" else "+"
  offst_hr <- abs(x[[8]]) %/% 60
  offst_mn <- abs(x[[8]]) %% 60
  offst_chr <- sprintf("%s%02d:%02d", offst_sgn_chr, offst_hr, offst_mn)
  out <- paste0(out, offst_chr)

  out
}

as.character.rtoml_local_datetime <- function(x) {
  out <- sprintf("%04d-%02d-%02dT%02d:%02d:%02d", x[[1]], x[[2]], x[[3]], x[[4]], x[[5]], x[[6]])

  if (x[[7]] != 0) {
    usec <- substr(sprintf("%.6f", x[[7]] / 1e6), 2, 8)
    out <- paste0(out, usec)
  }

  out
}

as.character.rtoml_local_date <- function(x) {
  out <- sprintf("%04d-%02d-%02d", x[[1]], x[[2]], x[[3]])

  out
}

as.character.rtoml_time <- function(x) {
  out <- sprintf("%02d:%02d:%02d", x[[1]], x[[2]], x[[3]])

  if (x[[4]] != 0) {
    usec <- substr(sprintf("%.6f", x[[4]] / 1e6), 2, 8)
    out <- paste0(out, usec)
  }

  out
}

transform_node <- function(x) {
  if (is.rtoml_datetime(x)) {
    list(
      type = yyjsonr::as_scalar("datetime"),
      value = yyjsonr::as_scalar(as.character(x))
    )
  } else if (is.rtoml_local_datetime(x)) {
    list(
      type = yyjsonr::as_scalar("datetime-local"),
      value = yyjsonr::as_scalar(as.character(x))
    )
  } else if (is.rtoml_local_date(x)) {
    list(
      type = yyjsonr::as_scalar("date-local"),
      value = yyjsonr::as_scalar(as.character(x))
    )
  } else if (is.rtoml_time(x)) {
    list(
      type = yyjsonr::as_scalar("time-local"),
      value = yyjsonr::as_scalar(as.character(x))
    )
  } else if (is.list(x) && !is.null(names(x))) {
    out <- lapply(x, transform_node)
    names(out) <- names(x)
    out
  } else if (is.list(x)) {
    lapply(x, transform_node)
  } else if (length(x) != 1) {
    lapply(x, transform_node)
  } else if (is.double(x)) {
    list(type = yyjsonr::as_scalar("float"), value = yyjsonr::as_scalar(format(x, digits = 16)))
  } else if (is.integer(x)) {
    list(type = yyjsonr::as_scalar("integer"), value = yyjsonr::as_scalar(as.character(x)))
  } else if (is.character(x)) {
    list(type = yyjsonr::as_scalar("string"), value = yyjsonr::as_scalar(x))
  } else if (is.logical(x)) {
    list(type = yyjsonr::as_scalar("bool"), value = yyjsonr::as_scalar(if (x) "true" else "false"))
  } else {
    x
  }
}

tagged <- transform_node(parsed)

tagged |> 
  yyjsonr::write_json_str() |> 
  cat()

close(f_text)
quit(status = 0)