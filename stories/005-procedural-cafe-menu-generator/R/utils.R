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

#' Select n unique random elements from a character vector
#' Falls back to sampling with replacement if more requested than available.
#' @param pool character vector
#' @param n integer, items to take
rand_pick <- function(pool, n = 1) {
  if (length(pool) < n) sample(pool, n, replace = TRUE)
  else sample(pool, n)
}

NULL
