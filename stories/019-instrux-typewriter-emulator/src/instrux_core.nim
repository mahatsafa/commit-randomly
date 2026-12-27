proc wavyAscii(text: string): string =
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
  # Only print nonempty lines
  result = ""
  if upper.strip() != "":
    result.add upper.stripTrailing() & "\n"
  if mid.strip() != "":
    result.add mid.stripTrailing() & "\n"
  if lower.strip() != "":
    result.add lower.stripTrailing() & "\n"

proc runInstruxLoop*() =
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
    elif cmd.startsWith("printwavy "):
      let toPrint = cmd[10..^1]
      let wavy = wavyAscii(toPrint)
      echo wavy
    elif cmd.startsWith("print "):
      let toPrint = cmd[6..^1]
      echo toPrint
    else:
      echo "Unrecognized command. Try 'print <text>', 'printwavy <text>' or 'quit'."
