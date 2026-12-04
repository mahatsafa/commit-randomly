package drawertide

object TideApp {
  val morning: Routine = Routine.of(
    Drawer("pegs"),
    Drawer("glue"),
    Drawer("pegs"),
    Drawer("glue"),
    Drawer("varnish"),
    Drawer("glue")
  )

  def main(args: Array[String]): Unit = {
    println("Checklist:")
    println(morning.checklist)
    println()
    val tide = morning.tideCode
    println(tide.summary)
  }
}
