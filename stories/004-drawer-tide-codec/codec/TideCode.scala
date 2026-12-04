package drawertide

/** Represents a compact string encoding of a routine, with mark mapping and habit tokens. */
final case class TideCode(
  marks: Map[Drawer, Char],       // mapping from drawer to its mark
  code: String,                   // original sequence of marks
  habits: Map[Char, String],      // mapping from habit token to pair of marks
  compressed: String              // habit-encoded and run-length collapsed string
) {
  /** Run-length encoded representation for backward compatibility. */
  def rle: String = compressed

  /** Decodes the compressed tide-code string back into a Routine. */
  def decode: Routine = {
    val reverseMarks: Map[Char, Drawer] = marks.map(_.swap)
    val expandedRle = TideCode.runLengthDecode(compressed)
    val rawMarks = TideCode.expandHabits(expandedRle, habits)
    val drawers = rawMarks.toList.map { ch =>
      reverseMarks.getOrElse(ch, throw new IllegalArgumentException(s"Unknown tide-mark character: '$ch'"))
    }
    Routine.of(drawers: _*)
  }

  /** Human-readable explanation of mapping, habit tokens, and code. */
  def summary: String = {
    val mappingStr = marks.toList
      .sortBy(_._2)
      .map { case (drawer, mark) => s"'$mark' = ${drawer.name}" }
      .mkString(", ")

    val habitStr = if (habits.isEmpty) "" else {
      val h = habits.toList.sortBy(_._1).map { case (tok, pair) => s"'$tok' = $pair" }.mkString(", ")
      s"\nHabits: $h"
    }

    s"Tide-marks: $code\nCompressed: $compressed\nMapping: $mappingStr$habitStr"
  }
}

object TideCode {
  /** Fixed dictionary tokens for common pairs. */
  val HabitTokens: List[Char] = List('A', 'B')

  /** List of ASCII "tide mark" chars. Prefer readable, non-alphanumeric. */
  private val tideMarks: Stream[Char] =
    (List('~', '|', '/', '\\', '-', '_', '^', '=', ':', ',', '.', '`', '*', '\'') ++
      (33 to 47).map(_.toChar)).distinct.toStream

  /**
   * Deterministically assigns each unique drawer to a unique tide-mark character,
   * encodes the routine as marks, replaces up to two common mark pairs with habit tokens,
   * and applies run-length encoding.
   */
  def encode(routine: Routine): TideCode = {
    val uniqueDrawers: List[Drawer] =
      routine.openings.map(_.drawer).distinct

    require(uniqueDrawers.size <= tideMarks.size,
      s"Too many unique drawers for available tide-marks (${tideMarks.size})")

    val marks: Map[Drawer, Char] =
      uniqueDrawers.zip(tideMarks).toMap

    val rawCode: String =
      routine.openings.map(opening => marks(opening.drawer)).mkString

    val (habitCode, habits) = replaceHabitPairs(rawCode)
    val compressed: String = runLengthEncode(habitCode)

    TideCode(marks, rawCode, habits, compressed)
  }

  /** Expand run-length encoded marks back into a string with habit tokens. */
  private[drawertide] def runLengthDecode(s: String): String = {
    if (s.isEmpty) return ""
    val sb = new StringBuilder
    var i = 0
    while (i < s.length) {
      val ch = s.charAt(i)
      i += 1
      var countStr = ""
      while (i < s.length && s.charAt(i).isDigit) {
        countStr += s.charAt(i)
        i += 1
      }
      val count = if (countStr.isEmpty) 1 else countStr.toInt
      for (_ <- 0 until count) {
        sb.append(ch)
      }
    }
    sb.result()
  }

  /** Replace habit tokens with their expanded mark pairs. */
  private[drawertide] def expandHabits(s: String, habits: Map[Char, String]): String = {
    var current = s
    val orderedTokens = HabitTokens.reverse.filter(habits.contains)
    for (tok <- orderedTokens) {
      current = current.replace(tok.toString, habits(tok))
    }
    current
  }

  /** Identify up to two most common adjacent pairs and replace them with habit tokens. */
  private def replaceHabitPairs(s: String): (String, Map[Char, String]) = {
    if (s.length < 2) return (s, Map.empty)

    var current = s
    val habits = scala.collection.mutable.LinkedHashMap[Char, String]()
    val availableTokens = HabitTokens.iterator

    while (availableTokens.hasNext && current.length >= 2) {
      val pairs = current.sliding(2).filter(_.length == 2).toList
      val counts = pairs.groupBy(identity).map { case (p, list) => (p, list.size) }
      val candidates = counts.filter(_._2 > 1).toList.sortBy { case (p, c) => (-c, p) }

      candidates.headOption match {
        case Some((bestPair, _)) =>
          val token = availableTokens.next()
          habits(token) = bestPair
          current = current.replaceAll(java.util.regex.Pattern.quote(bestPair), token.toString)
        case None =>
          return (current, habits.toMap)
      }
    }

    (current, habits.toMap)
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
