#' @param .error.class [\code{character}]\cr
#'  Additional classes for the condition signaled if the assertion fails, from most to least specific.
#'  These are prepended to the classes set by \pkg{checkmate}, see \code{\link{checkmateError}}.
#'  To keep successful assertions fast, the argument is only validated if the assertion fails.
