mstop = function(msg, ..., call. = NULL, error.class = NULL, type.class = NULL) {
  assertErrorClass(error.class)
  assertErrorClass(type.class, "type.class")
  # custom check functions may return more than one message
  msg = paste0(sprintf(msg, ...), collapse = "\n")
  stop(checkmateError(msg, call., c(error.class, type.class)))
}

# Must be called before classes are combined: c() would coerce invalid values to strings.
assertErrorClass = function(class, name = ".error.class") {
  assertCharacter(class, min.chars = 1L, any.missing = FALSE, null.ok = TRUE, .var.name = name)
}

# Derives the class of the signaled condition from the name of a check function, e.g.
# "checkDataFrame", "check_data_frame" and "pkg::checkDataFrame" yield "checkmate_data_frame".
# Returns NULL if there is no name, i.e. for a deparsed anonymous function.
deriveTypeClass = function(fun.name) {
  if (length(fun.name) != 1L || !grepl("^([[:alnum:]._]+:::?)?[[:alnum:]._]+$", fun.name))
    return(NULL)
  name = sub("^.*:", "", fun.name)
  name = sub("^check([_.]+|(?=[A-Z0-9]))", "", name, perl = TRUE)
  paste0("checkmate_", convertCamelCase(name))
}

`%and%` = function(lhs, rhs) {
  if (isTRUE(lhs)) rhs else lhs
}

`%nin%` = function(x, y) {
  !match(x, y, nomatch = 0L)
}

convertCamelCase = function(x) {
  tolower(gsub("((?<=[a-z0-9])[A-Z]|(?!^)[A-Z](?=[a-z]))", "_\\1", x, perl = TRUE))
}

#' @useDynLib checkmate c_guess_type
guessType = function(x) {
  .Call(c_guess_type, x)
}

isSameType = function(x, y) {
  identical(typeof(x), typeof(y)) || (is.numeric(x) && is.numeric(y))
}

array_collapse = function(x) {
  if (length(x) == 0L)
    return("[]")
  sprintf("['%s']", paste0(x, collapse = "','"))
}

capitalize = function(x) {
  substr(x, 1L, 1L) = toupper(substr(x, 1L, 1L))
  x
}

set_collapse = function(x) {
  if (length(x) == 0L)
    return("{}")
  sprintf("{'%s'}", paste0(unique(x), collapse = "','"))
}

set_msg = function(msg, what, ...) {
  if (is.null(what)) {
    sprintf(capitalize(msg), ...)
  } else {
    paste(capitalize(what), sprintf(msg, ...))
  }
}

check_subset_internal = function(x, choices, match, what = NULL) {
  qassert(choices, "a")
  if (length(choices) == 0L) {
    if (length(x) == 0L)
      return(TRUE)
    return(set_msg("must be a subset of the empty set, i.e. also empty", what))
  }

  if (!is.null(x)) {
    if (!isSameType(x, choices) && !allMissing(x)) {
      return(set_msg("must be a subset of %s, but has different type", what, set_collapse(choices)))
    }

    ii = match(x, choices)
    if (anyMissing(ii)) {
      return(set_msg(
        "must be a subset of %s, but has additional elements %s",
        what, set_collapse(choices), set_collapse(x[is.na(ii)])
      ))
    }
  }

  return(TRUE)
}

check_set_equal_internal = function(x, y, match, what = NULL) {
  if ((!isSameType(x, y) && !allMissing(x))) {
    return(set_msg("Must be setequal to %s, but has different type",
      what, set_collapse(y)))
  }

  ii = match(x, y)
  if (anyMissing(ii)) {
    return(set_msg("must be a permutation of set %s, but has extra elements %s",
      what, set_collapse(y), set_collapse(x[is.na(ii)])
    ))
  }

  ii = match(y, x)
  if (anyMissing(ii)) {
    return(set_msg("must be a set equal to %s, but is missing elements %s",
      what, set_collapse(y), set_collapse(y[is.na(ii)])
    ))
  }

  return(TRUE)
}

check_disjunct_internal = function(x, y, match, what = NULL) {
  if (length(x) == 0L || length(y) == 0L) {
    return(TRUE)
  }

  ii = match(x, y, 0L) > 0L
  if (any(ii)) {
    return(set_msg("must be disjunct from %s, but has elements %s",
      what,
      set_collapse(y),
      set_collapse(x[ii])
    ))
  }

  return(TRUE)
}
