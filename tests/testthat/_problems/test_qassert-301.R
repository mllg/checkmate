# Extracted from test_qassert.R:301

# setup ------------------------------------------------------------------------
library(testthat)
test_env <- simulate_test_env(package = "checkmate", path = "..")
attach(test_env, warn.conflicts = FALSE)

# prequel ----------------------------------------------------------------------
context("qtest")
xb = logical(10)
xb[5] = NA
xi = integer(10)
xi[5] = NA
xr = double(10)
xr[5] = NA
xc = complex(10)
xc[5] = NA
xl = as.list(1:10)
xl[5] = list(NULL)
xm = matrix(1:9, 3)
xm[2, 3] = NA
xd = data.frame(a=1:5, b=1:5)
xd$b[3] = NA
xf = factor(letters[1:10])
xf[5] = NA
xe = new.env()
xe$foo = 1
xp = as.POSIXct(Sys.time()) + 1:10
xp[5] = NA
expect_succ_all = function(x, rules) {
  xn = deparse(substitute(x))
  expect_true(qtest(x, rules),
    info = sprintf("rules: %s", paste(rules, collapse=",")), label = xn)
  expect_identical(qassert(x, rules), x,
    info = sprintf("rules: %s", paste(rules, collapse=",")), label = xn)
  expect_expectation_successful(qexpect(x, rules),
    info = sprintf("rules: %s", paste(rules, collapse=",")), label = xn)
}
expect_fail_all = function(x, rules, pattern = NULL) {
  xn = deparse(substitute(x))
  expect_false(qtest(x, rules),
    info = sprintf("rules: %s", paste0(rules, collapse=",")), label = xn)
  expect_error(qassert(x, rules), regexp = pattern,
    info = sprintf("rules: %s", paste0(rules, collapse=",")), label = xn)
  expect_expectation_failed(qexpect(x, rules),
    info = sprintf("rules: %s", paste0(rules, collapse=",")), label = xn)
}

# test -------------------------------------------------------------------------
a = 1
b = 2
x = 5
message_of = function(expr) conditionMessage(tryCatch(expr, error = identity))
expect_identical(message_of(qassert(a %in% b, "S1")),
    "Assertion on 'a %in% b' failed. Must be of class 'string', not 'logical'.")
expect_identical(message_of(qassert(x, "S1", .var.name = "x %% 2")),
    "Assertion on 'x %% 2' failed. Must be of class 'string', not 'double'.")
expect_identical(message_of(qassert(x, c("S1", "B1"), .var.name = "50% s")),
    "Assertion on '50% s' failed. One of the following must apply:\n * Must be of class 'string', not 'double'\n * Must be of class 'logical', not 'double'.")
