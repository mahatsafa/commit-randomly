package drawertide

/** Represents a compact string encoding of a routine, with mark mapping. */
final case class TideCode(
  marks: Map[Drawer, Char],       // mapping from drawer to its mark
  code: String,                   // original sequence of marks
  rle: String                     // run-length encoded code
) {
  /** Human-readable explanation of mapping and code. */
  def summary: String = {
    val mappingStr = marks.toList
      .sortBy(_._2)
      .map { case (drawer, mark) => s"'$mark' = ${drawer.name}" }
      .mkString(", ")

    s"Tide-marks: $code\nCollapsed (RLE): $rle\nMapping: $mappingStr"
  }
}

object TideCode {
  /** List of ASCII "tide mark" chars. Prefer readable, non-alphanumeric. */
  private val tideMarks: Stream[Char] =
    (List('~', '|', '/', '\\', '-', '_', '^', '=', ':', ',', '.', '`', '*', '\'') ++
      (33 to 47).map(_.toChar)).distinct.toStream

  /**
   * Deterministically assigns each unique drawer to a unique tide-mark character,
   * then encodes the routine as a string of those marks, and applies run-length encoding.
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

    val rle: String = runLengthEncode(code)

    TideCode(marks, code, rle)
  }

  /** Collapse repeated marks with run-length encoding: "aab" -> "a2b" */
  private def runLengthEncode(s: String): String = {
    if (s.isEmpty) return ""

    val sb = new StringBuilder
    var prev = s.head
    var count = 1

    for (c <- s.tail) {
      if (c == prev) count += 1
      else {
        sb.append(prev)
        if (count > 1) sb.append(count)
        count = 1
        prev = c
      }
    }
    sb.append(prev)
    if (count > 1) sb.append(count)
    sb.result()
  }
}
