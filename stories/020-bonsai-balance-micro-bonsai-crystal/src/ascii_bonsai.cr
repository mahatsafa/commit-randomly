class AsciiBonsai
  def self.render(health : Int32) : String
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
