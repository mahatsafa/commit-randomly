# Procedural Café Menu Generator (Step 1: Basic Menu Generator)

#' Generate a quirky café menu with reproducibility
#'
#' @param n_items Number of menu items to generate
#' @param seed Optional seed for reproducibility
#' @return A character vector of menu item names
generate_menu <- function(n_items = 8, seed = NULL) {
  if (!is.null(seed)) set.seed(seed)
  
  beverage_types <- c(
    "Coffee", "Tea", "Espresso", "Latte", "Mocha", "Cappuccino",
    "Matcha", "Chai", "Herbal Brew", "Cold Brew"
  )
  
  trait_adjectives <- c(
    "Velvet", "Dreamy", "Mischievous", "Quantum", "Sassy", "Lunar",
    "Nebula", "Rustic", "Noir", "Twilight", "Electric", "Maple", "Sultry"
  )
  
  menu_items <- character(n_items)
  used <- list()
  
  for (i in seq_len(n_items)) {
    repeat {
      adj <- sample(trait_adjectives, 1)
      bev <- sample(beverage_types, 1)
      name <- paste(adj, bev)
      # Avoid exact duplicates for variety
      if (!name %in% used) {
        menu_items[i] <- name
        used <- c(used, name)
        break
      }
    }
  }
  menu_items
}

#' Print generated menu to console
#'
#' @param menu_items Character vector of menu items
print_menu <- function(menu_items) {
  cat("=== Quirky Café Menu ===\n")
  for (i in seq_along(menu_items)) {
    cat(sprintf("%2d. %s\n", i, menu_items[i]))
  }
}

# Demo when sourced directly:
if (sys.nframe() == 0) {
  menu <- generate_menu(seed = 42)
  print_menu(menu)
}
