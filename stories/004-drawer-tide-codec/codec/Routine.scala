package drawertide

final case class Mismatch(index: Int, expected: Option[Drawer], actual: Option[Drawer]) {
  def summary: String = {
    val expStr = expected.map(_.name).getOrElse("<end of routine>")
    val actStr = actual.map(_.name).getOrElse("<end of routine>")
    s"Mismatch at step ${index + 1}: expected '$expStr', got '$actStr'"
  }
}

final case class Drawer private (name: String)

object Drawer {
  def apply(name: String): Drawer = {
    require(name != null, "drawer name must not be null")
    val trimmed = name.trim
    require(trimmed.nonEmpty, "drawer name must not be blank")
    new Drawer(trimmed)
  }
}

final case class Opening(drawer: Drawer)

final case class Routine(openings: List[Opening]) {
  def length: Int = openings.size

  def namesInOrder: List[String] = openings.map(_.drawer.name)

  def checklist: String =
    namesInOrder.zipWithIndex
      .map { case (name, index) => s"${index + 1}. $name" }
      .mkString("\n")

  def append(opening: Opening): Routine =
    copy(openings = openings :+ opening)

  def append(drawer: Drawer): Routine =
    append(Opening(drawer))

  /** Compute the tide-mark encoding for this routine. */
  def tideCode: TideCode =
    TideCode.encode(this)

  /** Finds the first mismatch between this routine (expected) and another routine (actual). */
  def firstMismatch(actual: Routine): Option[Mismatch] = {
    val maxLen = math.max(openings.length, actual.openings.length)
    for (i <- 0 until maxLen) {
      val expOpt = openings.lift(i).map(_.drawer)
      val actOpt = actual.openings.lift(i).map(_.drawer)
      if (expOpt != actOpt) {
        return Some(Mismatch(i, expOpt, actOpt))
      }
    }
    None
  }
}

object Routine {
  val empty: Routine = Routine(Nil)

  def of(drawers: Drawer*): Routine =
    Routine(drawers.toList.map(Opening(_)))
}
