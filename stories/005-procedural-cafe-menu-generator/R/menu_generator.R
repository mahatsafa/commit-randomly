# Procedural Café Menu Generator (Step 3: Cultural & Seasonal Twists)

source("R/utils.R")

#' Generate a quirky café menu with reproducibility and randomized cultural/seasonal twists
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

  # Weights for theme type: 40% cultural, 40% seasonal, 20% plain
  theme_type <- function() {
    pick <- runif(1)
    if (pick < 0.4) "cultural"
    else if (pick < 0.8) "seasonal"
    else "plain"
  }

  menu_items <- character(n_items)
  used_names <- list()

  for (i in seq_len(n_items)) {
    repeat {
      t_type <- theme_type()
      if (t_type == "plain") {
        adj <- sample(trait_adjectives, 1)
        core_adj <- adj
        ing_type <- if (runif(1) < 0.5) "spices" else "flavors"
        sub_pool <- ingredient_pool[[ing_type]]
        twist_desc <- NULL
      } else if (t_type == "cultural") {
        culture <- pick_theme(cultural_pool)
        adj <- sample(culture$adjectives, 1)
        core_adj <- paste0(adj, " (", culture$name, ")")
        # Mix: 50% from theme, 50% from global
        if (runif(1) < 0.5) {
          sub_pool <- unique(c(culture$ingredients, ingredient_pool$spices, ingredient_pool$flavors))
        } else {
          sub_pool <- unique(c(ingredient_pool$spices, ingredient_pool$flavors, culture$ingredients))
        }
        twist_desc <- paste0("Inspired by ", culture$name)
      } else {
        season <- pick_theme(seasonal_pool)
        adj <- sample(season$adjectives, 1)
        core_adj <- paste0(adj, " (", season$name, ")")
        # Prefer season-specific, but can fallback
        if (runif(1) < 0.7) {
          sub_pool <- unique(c(season$ingredients, ingredient_pool$spices, ingredient_pool$flavors))
        } else {
          sub_pool <- unique(c(ingredient_pool$spices, ingredient_pool$flavors, season$ingredients))
        }
        twist_desc <- paste0("Seasonal: ", season$name)
      }

      bev <- sample(beverage_types, 1)
      ingredient <- rand_pick(sub_pool, 1)
      milk <- rand_pick(ingredient_pool$milks, 1)
      topping <- if (runif(1) < 0.7) rand_pick(ingredient_pool$toppings, 1) else NULL

      core_name <- paste(core_adj, bev)
      if (!core_name %in% used_names) {
        desc <- paste0(
          core_name, " — ",
          ingredient, ", ",
          milk,
          if (!is.null(topping)) paste0(", topped with ", topping) else "",
          if (!is.null(twist_desc)) paste0(" [", twist_desc, "]") else ""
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
