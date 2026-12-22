context("checkmateError")

generic = c("checkmate_error", "simpleError", "error", "condition")

test_that("checkmateError constructs a condition", {
  e = checkmateError("foo")
  expect_identical(class(e), generic)
  expect_identical(conditionMessage(e), "foo")
  expect_null(conditionCall(e))

  e = checkmateError("foo", call = quote(f(x)), class = c("a", "b"))
  expect_identical(class(e), c("a", "b", generic))
  expect_identical(conditionCall(e), quote(f(x)))
})

test_that("checkmateError rejects invalid arguments", {
  expect_error(checkmateError(1), "'message'")
  expect_error(checkmateError(c("a", "b")), "'message'")
  expect_error(checkmateError(NA_character_), "'message'")
  expect_error(checkmateError("foo", class = 1), "'class'")
  expect_error(checkmateError("foo", class = NA_character_), "'class'")
  expect_error(checkmateError("foo", class = ""), "'class'")
})

test_that("failed assertions inherit from checkmate_error and simpleError", {
  coll = makeAssertCollection()
  assertNumber("a", add = coll)
  os = c("windows", "mac", "linux", "solaris")
  other_os = os[!vapply(os, testOS, NA)][1L]
  failing = list(
    generated = function() assertNumber("a"),
    assert_or = function() assert(checkNull(1), checkString(1)),
    assert_and = function() assert(checkNull(1), combine = "and"),
    qassert = function() qassert(1, "S1"),
    qassertr = function() qassertr(list(1), "S1"),
    matchArg = function() matchArg("z", c("a", "b")),
    asInteger = function() asInteger("a"),
    asCount = function() asCount("a"),
    asInt = function() asInt("a"),
    assertOS = function() assertOS(other_os),
    reportAssertions = function() reportAssertions(coll)
  )
  for (n in names(failing)) {
    e = tryCatch(failing[[n]](), error = identity)
    expect_identical(tail(class(e), 4L), generic, info = n)
  }
})

test_that("the message and call of a failed assertion are those of the caller", {
  f = function(x) assertNumber(x)
  e = tryCatch(f("a"), error = identity)
  expect_identical(conditionMessage(e), "Assertion on 'x' failed: Must be of type 'number', not 'character'.")
  expect_identical(conditionCall(e), quote(f("a")))
})
