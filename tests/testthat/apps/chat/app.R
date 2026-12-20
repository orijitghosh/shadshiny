library(shiny)
library(shadshiny)

# Both chat composers, each listing the messages its server received. The chat
# sits inside another module, so its ids are namespaced twice.
ui <- page_shad(
  shad_chat_ui(NS("outer")("chat"), height = "30vh"),
  textOutput("chat_received"),
  shad_chat_workbench_ui("workbench", height = "30vh"),
  textOutput("workbench_received")
)

server <- function(input, output, session) {
  chat <- reactiveVal(character())
  workbench <- reactiveVal(character())

  moduleServer("outer", function(input, output, session) {
    shad_chat_server("chat", handler = function(user_text, history) {
      chat(c(chat(), user_text))
      "Reply"
    })
  })
  shad_chat_workbench_server("workbench", handler = function(prompt, ...) {
    workbench(c(workbench(), prompt$text))
    "Reply"
  })

  output$chat_received <- renderText(paste(chat(), collapse = " | "))
  output$workbench_received <- renderText(paste(workbench(), collapse = " | "))
}

shinyApp(ui, server)
