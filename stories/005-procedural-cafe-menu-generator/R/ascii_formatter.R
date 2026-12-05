# ASCII Menu Formatter and File Exporter

#' Format a list of menu items into an ASCII café menu frame
#'
#' @param menu_items Character vector of menu items
#' @param title Title for the café menu
#' @param subtitle Optional subtitle line
#' @param file Output text file path (optional)
#' @param width Width of the ASCII box (default 64)
#' @return Invisibly returns the formatted ASCII string
format_ascii_menu <- function(menu_items, title = "THE QUIRKY CAFÉ", subtitle = "Artisan & Eccentric Brews", file = NULL, width = 64) {
  inner_width <- width - 4

  center_text <- function(txt, w) {
    if (nchar(txt) >= w) return(substr(txt, 1, w))
    pad <- (w - nchar(txt)) %/% 2
    rem <- w - nchar(txt) - pad
    paste0(paste(rep(" ", pad), collapse = ""), txt, paste(rep(" ", rem), collapse = ""))
  }

  wrap_text <- function(txt, w) {
    words <- unlist(strsplit(txt, " "))
    lines <- character()
    curr <- ""
    for (wrd in words) {
      if (nchar(curr) == 0) {
        curr <- wrd
      } else if (nchar(curr) + 1 + nchar(wrd) <= w) {
        curr <- paste(curr, wrd)
      } else {
        lines <- c(lines, curr)
        curr <- wrd
      }
    }
    if (nchar(curr) > 0) lines <- c(lines, curr)
    lines
  }

  border <- paste0("+", paste(rep("-", width - 2), collapse = ""), "+")
  divider <- paste0("+", paste(rep("=", width - 2), collapse = ""), "+")
  sub_divider <- paste0("|", paste(rep("-", width - 2), collapse = ""), "|")

  res <- c(
    border,
    paste0("| ", center_text(toupper(title), inner_width), " |"),
    if (nchar(subtitle) > 0) paste0("| ", center_text(subtitle, inner_width), " |") else NULL,
    divider
  )

  for (i in seq_along(menu_items)) {
    price_val <- sprintf("$%.2f", sample(seq(4.00, 8.50, by = 0.25), 1))
    parts <- unlist(strsplit(menu_items[i], " — "))
    item_name <- paste0(i, ". ", parts[1])
    item_desc <- if (length(parts) > 1) parts[2] else ""

    dots_needed <- inner_width - nchar(item_name) - nchar(price_val) - 1
    if (dots_needed > 2) {
      dot_str <- paste(rep(".", dots_needed), collapse = "")
      name_line <- paste0(item_name, " ", dot_str, " ", price_val)
    } else {
      name_line <- paste0(item_name, " ", price_val)
    }

    res <- c(res, paste0("| ", sprintf("%-*s", inner_width, name_line), " |"))

    if (nchar(item_desc) > 0) {
      desc_lines <- wrap_text(item_desc, inner_width - 4)
      for (dl in desc_lines) {
        indented <- paste0("    ", dl)
        res <- c(res, paste0("| ", sprintf("%-*s", inner_width, indented), " |"))
      }
    }

    if (i < length(menu_items)) {
      res <- c(res, sub_divider)
    }
  }

  res <- c(res, border)
  output_text <- paste(res, collapse = "\n")

  if (!is.null(file)) {
    writeLines(output_text, con = file)
    cat(sprintf("Menu exported to %s\n", file))
  }

  invisible(output_text)
}
