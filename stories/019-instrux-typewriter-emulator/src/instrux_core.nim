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
    elif cmd.startsWith("printwavy ") or cmd.startsWith("print "):
      if isJammed:
        echo "Typewriter is jammed! Type 'unjam' before typing more."
        continue
      let isWavy = cmd.startsWith("printwavy ")
      let rawText = if isWavy: cmd[10..^1] else: cmd[6..^1]
      let processed = applyJam(rawText)
      if isWavy:
        echo wavyAscii(processed)
      else:
        echo processed
    else:
      echo "Unrecognized command. Try 'print <text>', 'printwavy <text>', 'unjam' or 'quit'."
