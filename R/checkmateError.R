#' @title Create a checkmate Error Condition
#'
#' @description
#' Constructs the condition which is signaled if an assertion fails.
#' All failed assertions of this package inherit from class \dQuote{checkmate_error} and can thus be
#' handled separately from other errors, e.g. with \code{tryCatch(..., checkmate_error = function(e) ...)}.
#' As the condition also inherits from \dQuote{simpleError}, handlers for simple errors apply, too.
#'
#' Most conditions have an additional class naming the assertion which failed, e.g.
#' \dQuote{checkmate_data_frame} for \code{\link{assertDataFrame}}, \dQuote{checkmate_match_arg} for \code{\link{matchArg}} or
#' \dQuote{checkmate_assertions} for \code{\link{reportAssertions}}.
#' Note that this class does not tell why the assertion failed.
#' All functions which signal the condition have an argument \code{.error.class} to prepend custom classes.
#'
#' The function only creates the condition. Use \code{\link[base]{stop}} to signal it.
#'
#' Errors caused by invalid use of the package, e.g. a malformed rule in \code{\link{qassert}},
#' are not failed assertions and may be regular errors without this class.
#' The same holds for errors thrown by the C function \code{qassert} exported for other packages.
#'
#' @param message [\code{character(1)}]\cr
#'  Error message.
#' @param call [\code{call}]\cr
#'  Call to report in the error message, or \code{NULL}.
#' @param class [\code{character}]\cr
#'  Additional classes, from most to least specific.
#'  These are prepended to the class \dQuote{checkmate_error}.
#' @return Condition of class \dQuote{checkmate_error}, inheriting from \code{\link[base]{simpleError}}.
#' @family CustomConstructors
#' @export
#' @examples
#' f = function(x) assertNumber(x)
#' tryCatch(f("a"), checkmate_error = conditionMessage)
#'
#' # Handle a specific assertion
#' tryCatch(f("a"), checkmate_number = conditionMessage)
#'
#' # Provide a custom class
#' f = function(x) assertNumber(x, .error.class = "my_error")
#' tryCatch(f("a"), my_error = conditionMessage)
#'
#' # Signal a custom condition
#' tryCatch(
#'   stop(checkmateError("Not good", class = "my_error")),
#'   my_error = conditionMessage
#' )
checkmateError = function(message, call = NULL, class = NULL) {
  assertString(message)
  assertCharacter(class, min.chars = 1L, any.missing = FALSE, null.ok = TRUE)
  structure(
    class = c(class, "checkmate_error", "simpleError", "error", "condition"),
    list(message = message, call = call)
  )
}
