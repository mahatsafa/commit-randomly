package drawertide

/** Represents a compact string encoding of a routine, with mark mapping. */
final case class TideCode(
  marks: Map[Drawer, Char], // mapping from drawer to its mark
  code: String              // the sequence of marks
) {
  /** Human-readable explanation of mapping and code. */
  def summary: String = {
    val mappingStr = marks.toList
      .sortBy(_._2)
      .map { case (drawer, mark) => s"'$mark' = ${drawer.name}" }
      .mkString(", ")

    s"Tide-marks: $code\nMapping: $mappingStr"
  }
}

object TideCode {
  /** List of ASCII "tide mark" chars. Prefer readable, non-alphanumeric. */
  private val tideMarks: Stream[Char] =
    (List('~', '|', '/', '\\', '-', '_', '^', '=', ':', ',', '.', '`', '*', '\'') ++
      (33 to 47).map(_.toChar)).distinct.toStream

  /**
   * Deterministically assigns each unique drawer to a unique tide-mark character,
   * then encodes the routine as a string of those marks.
   */
  def encode(routine: Routine): TideCode = {
    val uniqueDrawers: List[Drawer] =
      routine.openings.map(_.drawer).distinct

    require(uniqueDrawers.size <= tideMarks.size,
      s"Too many unique drawers for available tide-marks (${tideMarks.size})")

    val marks: Map[Drawer, Char] =
      uniqueDrawers.zip(tideMarks).toMap

    val code: String =
      routine.openings.map(opening => marks(opening.drawer)).mkString

    TideCode(marks, code)
  }
}
