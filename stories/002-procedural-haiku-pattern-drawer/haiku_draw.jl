using .HaikuPatternDrawer

# Entry point for the demo
function main()
    # Optional: get phrase from ENV or user input, else random
    phrase = get(ENV, "HAIKU_PHRASE", nothing)
    if isnothing(phrase)
        grid = HaikuPatternDrawer.generate_haiku_grid()
        println("Procedural Haiku Pattern (5-7-5):")
    else
        grid = HaikuPatternDrawer.generate_haiku_grid(phrase=phrase)
        println("Procedural Haiku Pattern for phrase: \"$phrase\" (5-7-5):")
    end
    HaikuPatternDrawer.display_haiku_grid(grid)

    # Export and print location info
    filepath = HaikuPatternDrawer.export_haiku_grid(grid; phrase=phrase)
    println("\nPattern exported to: $filepath")
end

main()
