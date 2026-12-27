import strutils, random

var isJammed*: bool = false
var ghostModeActive*: bool = false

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

proc activateGhostMode(text: string): string =
  ## Reveals cryptic messages in GHOST mode based on the text.
  if text.contains("the secret"):
    ghostModeActive = true
    return "Whispers in the dark... 'The truth is hidden!'"
  return text

proc parsePrintCommand*(cmdLine: string, textPayload: var string, useWavy: var bool, useSmear: var bool): bool =
  ## Parses print commands with optional modifier flags such as 'wavy' and 'smear'.
  if not cmdLine.startsWith("print"):
    return false

  var rest = cmdLine.strip()
  useWavy = false
  useSmear = false

  if rest.startsWith("printwavy"):
    useWavy = true
    rest = rest[9..^1].strip()
  elif rest.startsWith("printsmear"):
    useSmear = true
    rest = rest[10..^1].strip()
  elif rest.startsWith("print"):
    rest = rest[5..^1].strip()

  while true:
    if rest.startsWith("wavy "):
      useWavy = true
      rest = rest[5..^1].strip()
    elif rest == "wavy":
      useWavy = true
      rest = ""
    elif rest.startsWith("smear "):
      useSmear = true
      rest = rest[6..^1].strip()
    elif rest == "smear":
      useSmear = true
      rest = ""
    else:
      break

  textPayload = rest
  return true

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
    else:
      var textPayload = ""
      var useWavy = false
      var useSmear = false
      if parsePrintCommand(cmd, textPayload, useWavy, useSmear):
        if isJammed:
          echo "Typewriter is jammed! Type 'unjam' before typing more."
          continue
        var output = textPayload
        if ghostModeActive:
          output = activateGhostMode(output)
        if useSmear:
          output = smearAscii(output)
        output = applyJam(output)
        if useWavy:
          output = wavyAscii(output)
        echo output
      else:
        echo "Unrecognized command. Try 'print [wavy] [smear] <text>', 'unjam' or 'quit'."
