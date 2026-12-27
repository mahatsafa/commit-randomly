import strutils, random

var isJammed*: bool = false

proc wavyAscii*(text: string): string =
  ## Returns a string with text displayed in wavy ASCII art style.
  ## Every odd character is shown one row above, even one below baseline.
  var upper = ""
  var mid = ""
  var lower = ""
  for i, c in text:
    if c == ' ':
      upper.add "  "
      mid.add  "  "
      lower.add "  "
    elif i mod 2 == 0:
      upper.add "  "
      mid.add  $c & " "
      lower.add "  "
    else:
      upper.add " " & $c
      mid.add  "  "
      lower.add " " & $c
  result = ""
  if upper.strip() != "":
    result.add upper.stripTrailing() & "\n"
  if mid.strip() != "":
    result.add mid.stripTrailing() & "\n"
  if lower.strip() != "":
    result.add lower.stripTrailing() & "\n"

proc smearAscii*(text: string): string =
  ## Simulates wet ink smearing on certain characters with ink marks or doubled strikes.
  result = ""
  for c in text:
    if c != ' ' and rand(1.0) < 0.25:
      case rand(2)
      of 0: result.add $c & "~"
      of 1: result.add $c & "="
      else: result.add $c & $c
    else:
      result.add c

proc applyJam(text: string): string =
  result = ""
  for i, c in text:
    if i > 2 and rand(1.0) < 0.15:
      isJammed = true
      result.add "[JAM]"
      return
    result.add c

proc runInstruxLoop*() =
  randomize()
  while true:
    stdout.write("> ")
    stdout.flushFile()
    let inputLine = stdin.readLine()
    if inputLine.len == 0:
      continue
    let cmd = inputLine.strip()
    if cmd.len == 0:
      continue
    if cmd == "quit":
      echo "Emulator session ended."
      break
    elif cmd == "unjam":
      if isJammed:
        isJammed = false
        echo "Clunk! The jammed typebars fall back into place."
      else:
        echo "The mechanism is already clear."
    elif cmd.startsWith("printwavy ") or cmd.startsWith("printsmear ") or cmd.startsWith("print "):
      if isJammed:
        echo "Typewriter is jammed! Type 'unjam' before typing more."
        continue
      if cmd.startsWith("printwavy "):
        let rawText = cmd[10..^1]
        let processed = applyJam(rawText)
        echo wavyAscii(processed)
      elif cmd.startsWith("printsmear "):
        let rawText = cmd[11..^1]
        let smeared = smearAscii(rawText)
        let processed = applyJam(smeared)
        echo processed
      else:
        let rawText = cmd[6..^1]
        let processed = applyJam(rawText)
        echo processed
    else:
      echo "Unrecognized command. Try 'print <text>', 'printwavy <text>', 'printsmear <text>', 'unjam' or 'quit'."
