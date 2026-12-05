# Procedural Café Menu Generator (Step 2: Ingredient Randomization)

source("R/utils.R")

#' Generate a quirky café menu with reproducibility and randomized ingredients
#'
#' @param n_items Number of menu items to generate
#' @param seed Optional seed for reproducibility
#' @return A character vector of menu item descriptions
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
  used_names <- list()

  for (i in seq_len(n_items)) {
    repeat {
      adj <- sample(trait_adjectives, 1)
      bev <- sample(beverage_types, 1)
      # Ingredients: always 1 flavor/spice (50/50), 1 milk, 1 topping (optional)
      ing_type <- if (runif(1) < 0.5) "spices" else "flavors"
      ingredient <- rand_pick(ingredient_pool[[ing_type]], 1)
      milk <- rand_pick(ingredient_pool$milks, 1)
      topping <- if (runif(1) < 0.7) rand_pick(ingredient_pool$toppings, 1) else NULL

      # Build full menu item name and description
      core_name <- paste(adj, bev)
      # Avoid name collisions (exact trait+bev)
      if (!core_name %in% used_names) {
        desc <- paste0(
          core_name, " — ",
          ingredient, ", ",
          milk,
          if (!is.null(topping)) paste0(", topped with ", topping) else ""
        )
        menu_items[i] <- desc
        used_names <- c(used_names, core_name)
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
