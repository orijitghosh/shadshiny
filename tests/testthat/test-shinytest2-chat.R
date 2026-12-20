# Enter clicks the send button from a script, so the composer keeps the focus
# and Shiny holds its latest text back for 250 ms. Pressing Enter sooner than
# that lost the message, or sent it without its last words. These tests press
# real keys with no pause in between.
expect_enter_sends_composer <- function(app, text_id, button_id, output) {
  browser <- app$get_chromote_session()
  type <- function(text) browser$Input$insertText(text = text)
  press_enter <- function(modifiers = 0) {
    for (event in c("keyDown", "keyUp")) {
      browser$Input$dispatchKeyEvent(
        type = event, key = "Enter", code = "Enter", windowsVirtualKeyCode = 13,
        text = if (event == "keyDown") "\r", modifiers = modifiers
      )
    }
  }
  # A wait that runs out leaves it to the expectations to say what is wrong.
  wait_for_js <- function(script) {
    try(app$wait_for_js(script, timeout = 5000), silent = TRUE)
  }
  composer <- sprintf("document.getElementById('%s')", text_id)
  wait_until_ready <- function() {
    wait_for_js(sprintf(
      "%s.value === '' && !document.getElementById('%s').disabled", composer, button_id
    ))
  }
  expect_received <- function(...) {
    messages <- paste(c(...), collapse = " | ")
    wait_for_js(sprintf(
      "document.getElementById('%s').textContent === %s",
      output, jsonlite::toJSON(messages, auto_unbox = TRUE)
    ))
    expect_identical(app$get_value(output = output), messages)
  }

  app$run_js(sprintf("%s.focus()", composer))
  type("hello")
  press_enter()
  expect_received("hello")

  # An empty composer sends nothing, so the last message isn't repeated.
  wait_until_ready()
  press_enter()

  # The server already has the first half when the rest is typed.
  type("first half")
  app$wait_for_value(input = text_id, ignore = list(NULL, "", "hello"))
  type(" second half")
  press_enter()
  expect_received("hello", "first half second half")

  # Shift+Enter starts a new line, and the Enter that accepts a word from an
  # input method doesn't send.
  wait_until_ready()
  type("line one")
  app$run_js(sprintf(
    "%s.dispatchEvent(new KeyboardEvent('keydown', {key: 'Enter', isComposing: true, bubbles: true, cancelable: true}))",
    composer
  ))
  press_enter(modifiers = 8)
  type("line two")
  press_enter()
  expect_received("hello", "first half second half", "line one\nline two")
}

test_that("Enter sends everything typed in the chat composer", {
  skip_if_no_shinytest2()
  app <- shinytest2::AppDriver$new(test_path("apps/chat"), name = "chat")
  withr::defer(app$stop())
  expect_enter_sends_composer(
    app, "outer-chat-text", "outer-chat-send", "chat_received"
  )
  expect_no_js_errors(app)
})

test_that("Enter sends everything typed in the chat workbench composer", {
  skip_if_no_shinytest2()
  app <- shinytest2::AppDriver$new(test_path("apps/chat"), name = "chat-workbench")
  withr::defer(app$stop())
  expect_enter_sends_composer(
    app, "workbench-text", "workbench-submit", "workbench_received"
  )
  expect_no_js_errors(app)
})
