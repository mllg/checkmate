#' @param .var.name [\code{character(1)}]\cr
#'  Name of the checked object to print in assertions. Defaults to
#'  the heuristic implemented in \code{\link{vname}}.
#' @param add [\code{AssertCollection}]\cr
#'  Collection to store assertion messages. See \code{\link{AssertCollection}}.
#' @param .error.class [\code{character}]\cr
#'  Additional classes for the condition signaled if the assertion fails, from most to least specific.
#'  These are prepended to the classes set by \pkg{checkmate}, see \code{\link{checkmateError}}.
#'  To keep successful assertions fast, the argument is only validated if the assertion fails.
#'  Ignored if \code{add} is provided.
