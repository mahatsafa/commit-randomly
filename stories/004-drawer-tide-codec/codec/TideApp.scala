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
    println("=== Morning Checklist ===")
    println(morning.checklist)
    println()

    val tide = morning.tideCode
    println("=== Spoken Tide Code ===")
    println(tide.summary)
    println()

    val restored = tide.decode
    println("=== Restored Routine ===")
    println(restored.checklist)
    println()

    morning.firstMismatch(restored) match {
      case Some(mismatch) =>
        println(s"Status: ${mismatch.summary}")
      case None =>
        println("Status: Restored routine matches original routine perfectly.")
    }
  }
}
