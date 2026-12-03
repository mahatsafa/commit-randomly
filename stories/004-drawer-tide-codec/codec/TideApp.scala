package drawertide

object TideApp {
  def main(args: Array[String]): Unit = {
    val routine = Routine.of(
      Drawer("pegs"),
      Drawer("glue"),
      Drawer("pegs")
    )
    println(routine.namesInOrder.mkString(" "))
  }
}
