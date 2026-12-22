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

test_that("failed assertions have the expected classes", {
  coll = makeAssertCollection()
  assertNumber("a", add = coll)
  os = c("windows", "mac", "linux", "solaris")
  other_os = os[!vapply(os, testOS, NA)][1L]

  failing = list(
    generated = function(...) assertNumber("a", ...),
    coerce = function(...) assertInt("a", coerce = TRUE, ...),
    assertOS = function(...) assertOS(other_os, ...),
    assert_or_single = function(...) assert(checkNull(1), ...),
    assert_or = function(...) assert(checkNull(1), checkString(1), ...),
    assert_and = function(...) assert(checkNull(1), combine = "and", ...),
    qassert = function(...) qassert(1, "S1", ...),
    qassertr = function(...) qassertr(list(1), "S1", ...),
    matchArg_type = function(...) matchArg(1, "a", ...),
    matchArg_choice = function(...) matchArg("z", c("a", "b"), ...),
    matchArg_several_type = function(...) matchArg(1, "a", several.ok = TRUE, ...),
    matchArg_several_subset = function(...) matchArg("z", c("a", "b"), several.ok = TRUE, ...),
    asInteger = function(...) asInteger("a", ...),
    asCount = function(...) asCount("a", ...),
    asInt = function(...) asInt("a", ...),
    reportAssertions = function(...) reportAssertions(coll, ...)
  )
  expected = list(
    generated = "checkmate_number",
    coerce = "checkmate_int",
    assertOS = "checkmate_os",
    assert_or_single = NULL,
    assert_or = NULL,
    assert_and = NULL,
    qassert = NULL,
    qassertr = NULL,
    matchArg_type = c("checkmate_match_arg", "checkmate_character"),
    matchArg_choice = c("checkmate_match_arg", "checkmate_choice"),
    matchArg_several_type = c("checkmate_match_arg", "checkmate_character"),
    matchArg_several_subset = c("checkmate_match_arg", "checkmate_subset"),
    asInteger = "checkmate_integerish",
    asCount = "checkmate_count",
    asInt = "checkmate_int",
    reportAssertions = "checkmate_assertions"
  )
  expect_identical(names(failing), names(expected))

  for (n in names(failing)) {
    f = failing[[n]]
    plain = tryCatch(f(), error = identity)
    expect_identical(class(plain), c(expected[[n]], generic), info = n)

    custom = tryCatch(f(.error.class = c("a", "b")), error = identity)
    expect_identical(class(custom), c("a", "b", expected[[n]], generic), info = n)
    expect_identical(conditionMessage(custom), conditionMessage(plain), info = n)

    # invalid classes must not be coerced to character
    for (invalid in list(1, NA_character_, "", TRUE))
      expect_error(f(.error.class = invalid), "'.error.class'", fixed = TRUE, info = n)
  }
})

test_that("all exported assertions have argument .error.class", {
  exports = getNamespaceExports("checkmate")
  funs = c(grep("^q?assert", exports, value = TRUE), "matchArg", "asInteger", "asInt", "asCount", "reportAssertions")
  expect_subset(c("assert", "assertNumber", "assert_number", "qassert", "qassertr"), funs)
  for (n in funs)
    expect_true(".error.class" %in% names(formals(getExportedValue("checkmate", n))), info = n)
})

test_that("the class of all exported assertions matches the function name", {
  exports = getNamespaceExports("checkmate")
  funs = grep("^assert_", exports, value = TRUE)
  expect_subset("assert_number", funs)
  aliases = c(assert_file = "assert_file_exists", assert_directory = "assert_directory_exists")
  for (n in funs) {
    code = paste0(deparse(body(getExportedValue("checkmate", n))), collapse = " ")
    found = regmatches(code, gregexpr("\"checkmate_[^\"]+\"", code))[[1L]]
    target = if (n %in% names(aliases)) aliases[[n]] else n
    expect_identical(found, sprintf("\"checkmate_%s\"", sub("^assert_", "", target)), info = n)
  }
})

test_that(".error.class is ignored if messages are collected", {
  coll = makeAssertCollection()
  expect_identical(assertNumber("a", add = coll, .error.class = "foo"), "a")
  assert(checkNull(1), add = coll, .error.class = "foo")
  expect_length(coll$getMessages(), 2L)
})

test_that("the message and call of a failed assertion are those of the caller", {
  f = function(x) assertNumber(x)
  e = tryCatch(f("a"), error = identity)
  expect_identical(conditionMessage(e), "Assertion on 'x' failed: Must be of type 'number', not 'character'.")
  expect_identical(conditionCall(e), quote(f("a")))
})

test_that("the call is unchanged by .error.class", {
  f = function(x) assertNumber(x, .error.class = "foo")
  expect_identical(conditionCall(tryCatch(f("a"), error = identity)), quote(f("a")))
  f = function(x) qassert(x, "N1", .error.class = "foo")
  expect_identical(conditionCall(tryCatch(f("a"), error = identity)), quote(f("a")))
})
