package drawertide

object TideApp {
  val morning: Routine = Routine.of(
    Drawer("pegs"),
    Drawer("glue"),
    Drawer("pegs"),
    Drawer("varnish"),
    Drawer("glue")
  )

  def main(args: Array[String]): Unit = {
    println(morning.checklist)
  }
}
