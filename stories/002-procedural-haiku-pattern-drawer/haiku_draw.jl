using .HaikuPatternDrawer

# Entry point for the demo
function main()
    grid = HaikuPatternDrawer.generate_haiku_grid()
    println("Procedural Haiku Pattern (5-7-5):")
    HaikuPatternDrawer.display_haiku_grid(grid)

    # Export and print location info
    filepath = HaikuPatternDrawer.export_haiku_grid(grid)
    println("\nPattern exported to: $filepath")
end

main()
