class AsciiBonsai
  # GrowthMode: healthy streak, decay streak, neutral, or default
  enum GrowthMode
    Normal
    Growth
    Decay
    Neutral
  end

  def self.render(health : Int32, growth_mode : GrowthMode = GrowthMode::Normal) : String
    # Mode-based variant
    case growth_mode
    when GrowthMode::Growth
      # More lush versions
      case health
      when 0..19
        <<-TREE
            ,
           /
          /
         /
        _||_
        TREE
      when 20..39
        <<-TREE
           (..)
          (....)
           /||\\
          / || \\
        ___||||___
        TREE
      when 40..59
        <<-TREE
           .  . . .
         (  (  ) ) )
        (  (....)  )
         / |||| \\
        /  ||||  \\
      ____|||||____
        TREE
      when 60..79
        <<-TREE
           ,@#@,#.@#.
          ,@##@##@##@#
         @##@####@##@##
           / |||| \\
          /  ||||  \\
      ____||||||____
        TREE
      else
        <<-TREE
           ,---.   ,---.   ,---.
         ( @#@# ) ( #@# ) ( @#@# )
        ( @#@#@#@#@#@#@#@#@#@#@ )
         ( @#@#@#@#@#@#@#@#@ )
            /  ||||  \\
           /   ||||   \\
        _______||||_______
        TREE
      end
    when GrowthMode::Decay
      # More bare and sad shapes
      case health
      when 0..19
        <<-TREE
            ,
           /
          /
         /
        _||_
        TREE
      when 20..39
        <<-TREE
          (  )
           ||
          / |
        ___||___
        TREE
      when 40..59
        <<-TREE
           .
         ( )
        (   )
         / |
        /  |
      ___||___
        TREE
      when 60..79
        <<-TREE
           .
         ( )
        ( . )
         / |
        /  |
      ___||___
        TREE
      else
        <<-TREE
           .
         ( )
        (   )
         / |
        /  |
      ___||___
        TREE
      end
    when GrowthMode::Neutral
      # Minimal change, maybe smaller or static
      case health
      when 0..19
        <<-TREE
            ,
           /
          /
         /
        _||_
        TREE
      when 20..39
        <<-TREE
           (..)
           /||
          / ||
        ___||___
        TREE
      when 40..59
        <<-TREE
           .  .
         (    )
         ( .. )
           /|\\
          / | \\
        ___||___
        TREE
      when 60..79
        <<-TREE
           .  .
         (    )
         ( .. )
           /|\\
          / | \\
        ___||___
        TREE
      else
        <<-TREE
           .  .
         (    )
         ( .. )
           /|\\
          / | \\
        ___||___
        TREE
      end
    else
      # Backward compatible: Normal mode
      case health
      when 0..19
        <<-TREE
            ,
           /
          /
         /
        _||_
        TREE
      when 20..39
        <<-TREE
           (..)
          (....)
           /||
          / ||
        ____||____
        TREE
      when 40..59
        <<-TREE
           .  .
         (  (  ) )
        (  (....) )
           / || \\
          /  ||  \\
        _____||_____
        TREE
      when 60..79
        <<-TREE
           ,@#@,#.
          ,@##@##@#
         @##@####@##
           / || \\
          /  ||  \\
        _____||_____
        TREE
      else
        <<-TREE
          ,---.   ,---.
         ( @#@# ) ( #@# )
        ( @#@#@#@#@#@#@ )
         ( @#@#@#@#@#@ )
            /  ||  \\
           /   ||   \\
        _______||_______
        TREE
      end
    end
  end
end
