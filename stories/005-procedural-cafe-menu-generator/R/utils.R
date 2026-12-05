# Utility functions and ingredient pools for menu generator

ingredient_pool <- list(
  spices = c(
    "Cinnamon", "Cardamom", "Star Anise", "Clove", "Black Pepper",
    "Ginger", "Nutmeg", "Allspice", "Sichuan Pepper", "Pink Peppercorn"
  ),
  flavors = c(
    "Vanilla", "Orange Zest", "Lavender", "Rose", "Mint",
    "Hazelnut", "Salted Caramel", "Maple", "Almond", "Coconut"
  ),
  milks = c(
    "Oat Milk", "Almond Milk", "Whole Milk", "Soy Milk", "Coconut Milk",
    "Cashew Milk", "Goat Milk", "Macadamia Milk"
  ),
  toppings = c(
    "Whipped Cream", "Toasted Marshmallow", "Chocolate Shavings",
    "Crushed Pistachio", "Honey Drizzle", "Edible Flowers",
    "Cocoa Powder", "Cinnamon Dust", "Candied Ginger"
  )
)

cultural_pool <- list(
  Turkish = list(
    adjectives = c("Ottoman", "Bazaar", "Sultan's", "Istanbul"),
    ingredients = c("Cardamom", "Pistachio", "Rose", "Honey", "Clove")
  ),
  Nordic = list(
    adjectives = c("Frost", "Nordic", "Midnight Sun", "Viking"),
    ingredients = c("Juniper", "Lingonberry", "Sea Buckthorn", "Clove", "Cardamom")
  ),
  Japanese = list(
    adjectives = c("Zen", "Kyoto", "Sakura", "Samurai", "Matcha"),
    ingredients = c("Matcha", "Sakura", "Yuzu", "Black Sesame", "Kinako")
  ),
  French = list(
    adjectives = c("Parisian", "Café de", "Chic", "Amour"),
    ingredients = c("Lavender", "Vanilla", "Hazelnut", "Almond", "Cocoa Powder")
  ),
  Mexican = list(
    adjectives = c("Aztec", "Mayan", "Fiesta", "Sol"),
    ingredients = c("Cinnamon", "Chocolate", "Chili", "Vanilla", "Honey")
  ),
  Italian = list(
    adjectives = c("Roma", "Dolce", "Milano", "Espresso", "Siena"),
    ingredients = c("Espresso", "Hazelnut", "Almond", "Cinnamon", "Chocolate")
  )
)

seasonal_pool <- list(
  Spring = list(
    adjectives = c("Bloom", "Fresh", "Vernal"),
    ingredients = c("Lavender", "Mint", "Sakura", "Orange Zest", "Elderflower")
  ),
  Summer = list(
    adjectives = c("Iced", "Sunny", "Citrus"),
    ingredients = c("Mint", "Yuzu", "Coconut", "Lime", "Berries")
  ),
  Autumn = list(
    adjectives = c("Harvest", "Maple", "Spiced"),
    ingredients = c("Maple", "Nutmeg", "Pumpkin", "Apple", "Cinnamon")
  ),
  Winter = list(
    adjectives = c("Frosted", "Winter", "Noel"),
    ingredients = c("Ginger", "Peppermint", "Clove", "Chocolate", "Cranberry")
  )
)

#' Select n unique random elements from a character vector
#' Falls back to sampling with replacement if more requested than available.
#' @param pool character vector
#' @param n integer, items to take
rand_pick <- function(pool, n = 1) {
  if (length(pool) < n) sample(pool, n, replace = TRUE)
  else sample(pool, n)
}

#' Given a cultural or seasonal pool, pick a random theme or a specified target
#' @param pool list of named lists (each with $adjectives and $ingredients)
#' @param target optional character string specifying theme name
#' @return list with name, adjectives, ingredients
pick_theme <- function(pool, target = NULL) {
  if (!is.null(target)) {
    match_idx <- match(tolower(target), tolower(names(pool)))
    if (is.na(match_idx)) {
      stop(sprintf("Unknown theme '%s'. Valid options: %s", target, paste(names(pool), collapse = ", ")))
    }
    theme_name <- names(pool)[match_idx]
  } else {
    theme_name <- sample(names(pool), 1)
  }

  list(
    name = theme_name,
    adjectives = pool[[theme_name]]$adjectives,
    ingredients = pool[[theme_name]]$ingredients
  )
}

NULL
