# Extracted from test_qassertr.R:80

# setup ------------------------------------------------------------------------
library(testthat)
test_env <- simulate_test_env(package = "checkmate", path = "..")
attach(test_env, warn.conflicts = FALSE)

# prequel ----------------------------------------------------------------------
context("qtestr")
expect_succ_all = function(x, rules) {
  xn = deparse(substitute(x))
  expect_true(qtestr(x, rules),
    info = sprintf("rules: %s", paste0(rules, collapse=",")), label = xn)
  expect_identical(qassertr(x, rules), x,
    info = sprintf("rules: %s", paste0(rules, collapse=",")), label = xn)
  expect_expectation_successful(qexpectr(x, rules),
    info = sprintf("rules: %s", paste0(rules, collapse=",")), label = xn)
}
expect_fail_all = function(x, rules, pattern = NULL) {
  xn = deparse(substitute(x))
  expect_false(qtestr(x, rules),
    info = sprintf("rules: %s", paste0(rules, collapse=",")), label = xn)
  expect_error(qassertr(x, rules), regexp = pattern,
    info = sprintf("rules: %s", paste0(rules, collapse=",")), label = xn)
  expect_expectation_failed(qexpectr(x, rules),
    info = sprintf("rules: %s", paste0(rules, collapse=",")), label = xn)
}

# test -------------------------------------------------------------------------
message_of = function(expr) conditionMessage(tryCatch(expr, error = identity))
expect_identical(message_of(qassertr(list("50%" = 1), "S1", .var.name = "x")),
    "Assertion on 'x', element '50%' (1), failed. Must be of class 'string', not 'double'.")
expect_identical(message_of(qassertr(list(1), "S1", .var.name = "a %in% b")),
    "Assertion on 'a %in% b', element 1, failed. Must be of class 'string', not 'double'.")
