# shadshiny

shadshiny gives your Shiny app the look of
[shadcn/ui](https://ui.shadcn.com). You write normal R code, and there
is no React or npm to set up.

It comes with 73 accessible, themeable components, from buttons and date
pickers to dialogs, data tables and a chat window. They behave like the
Shiny inputs you already use, and they work alongside bslib.

**[Browse the
components](https://orijitghosh.github.io/shadshiny/articles/components.html)**
or [read the docs](https://orijitghosh.github.io/shadshiny/).

![A dashboard built with shadshiny](reference/figures/dashboard.png)

A dashboard built with shadshiny

## Installation

``` r

install.packages("shadshiny")
```

For the development version:

``` r

# install.packages("pak")
pak::pak("orijitghosh/shadshiny")
```

## A small example

``` r

library(shiny)
library(shadshiny)

ui <- page_shad(
  theme_preset = "violet",
  shad_card(
    shad_card_header(shad_card_title("Pick a plan")),
    shad_card_content(
      shad_select("plan", label = "Plan", selected = "pro",
                  choices = c(Free = "free", Pro = "pro", Team = "team")),
      shad_switch("dark", label = "Dark mode")
    ),
    shad_card_footer(shad_button("Save", inputId = "save"))
  )
)

server <- function(input, output, session) {
  observeEvent(input$dark, update_shad_theme(dark = input$dark))
  observeEvent(input$save, shad_toast_success(paste("Saved:", input$plan)))
}

shinyApp(ui, server)
```

## What’s included

### Inputs

Every input works the way Shiny inputs do. You read it with `input$id`,
and change it from the server with the matching `update_shad_*()`
function. Modules and bookmarking work too.

``` r

# in the UI
shad_slider("rows", label = "Rows", min = 10, max = 100, value = 25)
shad_button("Reset", inputId = "reset")

# in the server
observeEvent(input$reset, update_shad_slider("rows", value = 25))
```

### Themes and dark mode

There are 12 colour presets: slate, stone, zinc, mauve, olive, mist,
taupe, blue, green, rose, violet and orange. Choose one when you build
the page:

``` r

page_shad(theme_preset = "green")
```

You can also switch while the app is running:

``` r

update_shad_theme(preset = "violet", dark = TRUE)
```

If none of them fit, make your own with
[`shad_theme()`](https://orijitghosh.github.io/shadshiny/reference/shad_theme.md).
Dark mode also follows
[`bslib::input_dark_mode()`](https://rstudio.github.io/bslib/reference/input_dark_mode.html)
if you already use it.

### Data tables

Tables can be sorted, filtered and paged in the browser, and your app
can see which rows are selected.

``` r

# in the UI
shad_data_table("flowers", iris, selection = "multiple", filter = "global")
verbatimTextOutput("picked")

# in the server
output$picked <- renderPrint(input$flowers$selected)
```

If your data is too big to send to the browser,
[`shad_data_table_server()`](https://orijitghosh.github.io/shadshiny/reference/shad_data_table_server.md)
loads one page at a time (experimental).

### Forms

Add rules to your inputs, and error messages show up under each field.
The submit button stays disabled until everything is valid.

``` r

# in the UI
shad_input("email", label = "Email")
shad_button("Join", inputId = "join")

# in the server
v <- shad_validator()
v$add_rule("email", shad_rule_required())
v$add_rule("email", shad_rule_email())
v$bind_submit("join")
v$enable()
```

### Dashboards

Value boxes and small charts follow your theme, including dark mode.

``` r

# in the UI
shad_grid(
  min_width = "14rem",
  shad_value_box("1,204", "Sessions", delta = "+8%",
                 sparkline = shad_sparkline(c(4, 6, 5, 9, 12))),
  shad_value_box("32", "Open tickets", delta = "-3%")
)
```

There are also matching themes for ggplot2, plotly and echarts4r plots
(experimental).

### Page layouts

[`shad_page_sidebar()`](https://orijitghosh.github.io/shadshiny/reference/shad_page_sidebar.md)
and
[`shad_page_navbar()`](https://orijitghosh.github.io/shadshiny/reference/shad_page_navbar.md)
set up a whole page for you. To see which item is selected, use
`input$sidebar$active` or `input$navbar`.

``` r

ui <- shad_page_sidebar(
  title = "My app",
  sidebar = shad_sidebar(
    shad_sidebar_item("home", "Home", active = TRUE),
    shad_sidebar_item("reports", "Reports")
  ),
  "Page content goes here"
)
```

### Dialogs and messages

You can open a dialog or show a message from the server at any time.

``` r

# in the UI
shad_button("Delete project", inputId = "delete")

# in the server
observeEvent(input$delete, {
  shad_show_dialog(shad_dialog(
    "confirm",
    title = "Delete this project?",
    description = "You can't undo this.",
    footer = tagList(
      shad_dialog_close_button(),
      shad_button("Delete", inputId = "confirm_delete", variant = "destructive")
    )
  ))
})

observeEvent(input$confirm_delete, shad_toast_success("Project deleted"))
```

### Chat

[`shad_chat_ui()`](https://orijitghosh.github.io/shadshiny/reference/shad_chat_ui.md)
and
[`shad_chat_server()`](https://orijitghosh.github.io/shadshiny/reference/shad_chat_server.md)
give you a chat window. You write the function that replies:

``` r

# in the UI
shad_chat_ui("chat")

# in the server
shad_chat_server("chat", handler = function(user_text, history) {
  paste("You said:", user_text)
})
```

To talk to a real model, return a stream from a package like `ellmer`
instead (experimental).

## Example apps

Run any of these with
[`shad_run_example()`](https://orijitghosh.github.io/shadshiny/reference/shad_run_example.md),
for example `shad_run_example("02-analytics-dashboard")`.

| App | What it shows |
|----|----|
| `kitchen-sink` | Every component in one place |
| `01-auth-onboarding` | Sign in, a setup wizard and a one-time code |
| `02-analytics-dashboard` | An admin dashboard with charts and a team list |
| `03-support-chat` | A support inbox with conversations and attachments |
| `04-storefront` | A product page with a cart and reviews |
| `05-settings-profile` | Profile, notification and appearance settings |
| `06-docs-reader` | A documentation site with search |
| `07-data-explorer` | A data table with summary boxes and plots |
| `08-llm-chat` | A streaming chat, ready to connect to a language model (experimental) |
| `09-app-shell` | A full page layout with a sidebar and a command palette |

## Guides

- [Get
  started](https://orijitghosh.github.io/shadshiny/articles/shadshiny.html)
- [Theming](https://orijitghosh.github.io/shadshiny/articles/theming.html):
  colour presets, dark mode and your own palette
- [Layout](https://orijitghosh.github.io/shadshiny/articles/layout.html):
  page shells, sidebars and grids
- [Forms](https://orijitghosh.github.io/shadshiny/articles/forms.html):
  inputs and validation
- [Data
  tables](https://orijitghosh.github.io/shadshiny/articles/data-tables.html):
  sorting, filtering, paging and row selection
- [Dashboards and
  charts](https://orijitghosh.github.io/shadshiny/articles/charts.html):
  value boxes, sparklines and plots that match your theme
- [Dialogs and other
  overlays](https://orijitghosh.github.io/shadshiny/articles/overlays-and-server.html)
- [Chat](https://orijitghosh.github.io/shadshiny/articles/chat.html): a
  streaming chat window, which you can connect to `ellmer`
  (experimental)
- [Moving from base
  Shiny](https://orijitghosh.github.io/shadshiny/articles/migrating-inputs.html):
  which shadshiny function replaces which Shiny one

Full component list

A `+` marks a component that shadcn/ui doesn’t have.

**Display & typography**

|  |  |  |  |
|----|----|----|----|
| `shad_button` | `shad_badge` | `shad_avatar` | `shad_card` |
| `shad_alert` | `shad_separator` | `shad_skeleton` | `shad_spinner` |
| `shad_aspect_ratio` | `shad_label` | `shad_progress` | `shad_breadcrumb` |
| `shad_table` | `shad_kbd` | `shad_code` | typography (`shad_h1` to `shad_p`) |
| `shad_item` | `shad_empty` | `shad_button_group` | `shad_kbd_group` + |
| `shad_code_block` + | `shad_scroll_fade` + | `shad_shimmer` + |  |

**Form inputs**

|  |  |  |  |
|----|----|----|----|
| `shad_input` | `shad_textarea` | `shad_checkbox` | `shad_switch` |
| `shad_radio_group` | `shad_toggle` | `shad_toggle_group` | `shad_slider` |
| `shad_select` | `shad_native_select` | `shad_combobox` | `shad_input_otp` |
| `shad_calendar` | `shad_date_picker` | `shad_form_field` | `shad_input_group` |
| `shad_fieldset` `+` | `shad_field_group` `+` | `shad_field_separator` `+` |  |
| `shad_number_input` `+` | `shad_rating` `+` | `shad_dropzone` `+` |  |

**Overlays**

|  |  |  |  |
|----|----|----|----|
| `shad_dialog` | `shad_alert_dialog` | `shad_sheet` | `shad_drawer` |
| `shad_popover` | `shad_tooltip` | `shad_hover_card` | `shad_dropdown_menu` |
| `shad_context_menu` | `shad_menubar` | `shad_command` | `shad_toast` |
| `shad_command_palette` | `shad_show_dialog` |  |  |

**Navigation & structure**

|  |  |  |  |
|----|----|----|----|
| `shad_tabs` | `shad_accordion` | `shad_collapsible` | `shad_pagination` |
| `shad_scroll_area` | `shad_resizable` | `shad_carousel` | `shad_navigation_menu` |
| `shad_sidebar_layout` | `shad_stepper` `+` | `shad_tree` `+` |  |
| `shad_container` `+` | `shad_stack` `+` | `shad_grid` `+` | `shad_page_sidebar` `+` |
| `shad_page_navbar` `+` | `shad_questionnaire` `+` |  |  |

**Data, dashboards & flow**

|  |  |  |  |
|----|----|----|----|
| `shad_data_table` | `shad_value_box` `+` | `shad_chart_container` | `shad_timeline` `+` |
| `shad_sparkline` `+` | `shad_mini_donut` `+` | `shad_validator` | `shad_form_message` |
| `shad_form_summary` `+` | `shad_theme` |  |  |

**Chat / AI kit**

|  |  |  |  |
|----|----|----|----|
| `shad_message` | `shad_bubble` | `shad_attachment` | `shad_marker` |
| `shad_message_scroller` | `shad_chat_ui` `+` | `shad_chat_server` `+` |  |

## API stability

shadshiny is still experimental. Most of it is settling down, but the
parts below are more likely to change before version 1.0.

What may still change

- Importing themes:
  [`shad_theme_from_registry()`](https://orijitghosh.github.io/shadshiny/reference/shad_theme_from_registry.md)
- Chart themes:
  [`shad_theme_ggplot2()`](https://orijitghosh.github.io/shadshiny/reference/shad_theme_ggplot2.md),
  [`shad_scale_color_shad()`](https://orijitghosh.github.io/shadshiny/reference/shad_theme_ggplot2.md),
  [`shad_scale_fill_shad()`](https://orijitghosh.github.io/shadshiny/reference/shad_theme_ggplot2.md),
  [`shad_theme_plotly()`](https://orijitghosh.github.io/shadshiny/reference/shad_theme_plotly.md),
  [`shad_theme_echarts4r()`](https://orijitghosh.github.io/shadshiny/reference/shad_theme_echarts4r.md)
- Server-side data tables:
  [`shad_data_table_server()`](https://orijitghosh.github.io/shadshiny/reference/shad_data_table_server.md)
- Questionnaires:
  [`shad_questionnaire()`](https://orijitghosh.github.io/shadshiny/reference/shad_questionnaire.md),
  [`shad_question()`](https://orijitghosh.github.io/shadshiny/reference/shad_question.md),
  [`update_shad_questionnaire()`](https://orijitghosh.github.io/shadshiny/reference/update_shad_questionnaire.md)
- Task buttons:
  [`bind_shad_task_button()`](https://orijitghosh.github.io/shadshiny/reference/bind_shad_task_button.md)
- The AI workbench:
  [`shad_chat_workbench_ui()`](https://orijitghosh.github.io/shadshiny/reference/shad_chat_workbench_ui.md),
  [`shad_chat_workbench_server()`](https://orijitghosh.github.io/shadshiny/reference/shad_chat_workbench_server.md)
- Field groups:
  [`shad_fieldset()`](https://orijitghosh.github.io/shadshiny/reference/shad_fieldset.md),
  [`shad_field_group()`](https://orijitghosh.github.io/shadshiny/reference/shad_field_group.md),
  [`shad_field_separator()`](https://orijitghosh.github.io/shadshiny/reference/shad_field_separator.md)
- Chat: live integrations with external chat stream providers

## Feedback

Found a bug, or missing a component? Please [open an
issue](https://github.com/orijitghosh/shadshiny/issues).

## Credits

The design comes from [shadcn/ui](https://ui.shadcn.com), which builds
on [Radix UI](https://www.radix-ui.com). shadshiny is an independent
project and includes no code from either one. The colour values follow
shadcn/ui (MIT), and the icons are from [Lucide](https://lucide.dev)
(ISC), some of them based on [Feather](https://feathericons.com) (MIT).
Their licence notices are in
[`inst/COPYRIGHTS`](https://orijitghosh.github.io/shadshiny/inst/COPYRIGHTS).

shadshiny is released under the [MIT
License](https://orijitghosh.github.io/shadshiny/LICENSE).
