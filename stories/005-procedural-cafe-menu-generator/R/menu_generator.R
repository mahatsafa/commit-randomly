# Procedural Café Menu Generator (Step 4: Seed & Region/Season Focus)

source("R/utils.R")

#' Generate a quirky café menu with reproducibility and region/season focus options
#'
#' @param n_items Number of menu items to generate
#' @param seed Optional seed for reproducibility
#' @param region Optional regional focus (e.g., "Turkish", "Japanese")
#' @param season Optional seasonal focus (e.g., "Winter", "Spring")
#' @return A character vector of menu item descriptions
generate_menu <- function(n_items = 8, seed = NULL, region = NULL, season = NULL) {
  if (!is.null(seed)) set.seed(seed)

  if (!is.null(region)) pick_theme(cultural_pool, region)
  if (!is.null(season)) pick_theme(seasonal_pool, season)

  beverage_types <- c(
    "Coffee", "Tea", "Espresso", "Latte", "Mocha", "Cappuccino",
    "Matcha", "Chai", "Herbal Brew", "Cold Brew"
  )

  trait_adjectives <- c(
    "Velvet", "Dreamy", "Mischievous", "Quantum", "Sassy", "Lunar",
    "Nebula", "Rustic", "Noir", "Twilight", "Electric", "Maple", "Sultry"
  )

  theme_type <- function() {
    if (!is.null(region) && !is.null(season)) {
      if (runif(1) < 0.5) "cultural" else "seasonal"
    } else if (!is.null(region)) {
      "cultural"
    } else if (!is.null(season)) {
      "seasonal"
    } else {
      pick <- runif(1)
      if (pick < 0.4) "cultural"
      else if (pick < 0.8) "seasonal"
      else "plain"
    }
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
        culture <- pick_theme(cultural_pool, region)
        adj <- sample(culture$adjectives, 1)
        core_adj <- paste0(adj, " (", culture$name, ")")
        if (runif(1) < 0.5) {
          sub_pool <- unique(c(culture$ingredients, ingredient_pool$spices, ingredient_pool$flavors))
        } else {
          sub_pool <- unique(c(ingredient_pool$spices, ingredient_pool$flavors, culture$ingredients))
        }
        twist_desc <- paste0("Inspired by ", culture$name)
      } else {
        season_info <- pick_theme(seasonal_pool, season)
        adj <- sample(season_info$adjectives, 1)
        core_adj <- paste0(adj, " (", season_info$name, ")")
        if (runif(1) < 0.7) {
          sub_pool <- unique(c(season_info$ingredients, ingredient_pool$spices, ingredient_pool$flavors))
        } else {
          sub_pool <- unique(c(ingredient_pool$spices, ingredient_pool$flavors, season_info$ingredients))
        }
        twist_desc <- paste0("Seasonal: ", season_info$name)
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
  cat("--- Default Menu (Seed 42) ---\n")
  menu <- generate_menu(seed = 42)
  print_menu(menu)

  cat("\n--- Japanese Focus (Seed 101) ---\n")
  menu_jp <- generate_menu(n_items = 4, seed = 101, region = "Japanese")
  print_menu(menu_jp)

  cat("\n--- Winter Focus (Seed 202) ---\n")
  menu_winter <- generate_menu(n_items = 4, seed = 202, season = "Winter")
  print_menu(menu_winter)
}
